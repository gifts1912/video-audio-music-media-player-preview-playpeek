#!/bin/sh
# 构建随 PlayPeek 分发的 ffmpeg（LGPL-2.1-or-later，不带任何 GPL 或 nonfree 部件）。
#
#   scripts/build-ffmpeg.sh <ffmpeg 源码目录> <目标> <输出目录> [dev]
#
# 目标和在哪里构建：
#   darwin-arm64、darwin-x64        在 Mac 上（Xcode 命令行工具）
#   linux-x64、linux-arm64          在 x64 的 Linux 上（scripts/build-ffmpeg-docker.sh 在 ubuntu:24.04 容器里装好工具再调这个脚本）；
#                                   arm64 是交叉编译。静态链接，不依赖系统的库
#   win32-x64、win32-arm64          同一个容器里用 mingw-w64 交叉编译（arm64 用 llvm-mingw，LLVM_MINGW 指向它的目录）
# Linux 和 Windows 还要 libvpx 的源码：环境变量 LIBVPX_SRC 指向解开的目录。
#
# 这份构建只做一件事：把浏览器播不了的文件解码，再转成浏览器能播的分片 MP4，或原样换封装。
#   - 解码器、解封装器、解析器全部保留（全是 ffmpeg 自带的，LGPL）；
#   - 画面编码器：Mac 用系统的 VideoToolbox（H.264），Windows 用系统的 Media Foundation（h264_mf，H.264）并带 libvpx 的 VP9 作后备，
#     Linux 没有到处都能用的系统编码器，用 libvpx 的 VP9。libvpx 是 BSD 许可、免专利费；H.264 都交给操作系统自己的编码器，
#     包里没有任何 H.264 编码器的代码（不带 x264，也不带 OpenH264：自己编译进来的 OpenH264 不在思科的专利授权范围内）；
#   - 其余编码器只有自带的 AAC、截图和封面用的 MJPEG/PNG、字幕转出的 WebVTT、波形用的 PCM；
#   - 没有 --enable-gpl、--enable-nonfree，不链接 x264、x265、fdk-aac。构建完用 `ffmpeg -L` 和 `-buildconf` 核对。
#
# 第四个参数写 dev 时构建“开发用”的完整版（全部自带编码器和 lavfi，另带 ffprobe），只用来生成测试样本，不分发（只支持 Mac）。
set -eu

SRC=$(cd "$1" && pwd)
TARGET=$2
OUT=$3
MODE=${4:-runtime}
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
BUILD="$OUT/build-$TARGET-$MODE"
DEPS="$OUT/deps-$TARGET"
rm -rf "$BUILD" "$DEPS"
mkdir -p "$BUILD" "$DEPS"
JOBS=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)

COMMON="--disable-debug --disable-doc --disable-ffplay --disable-network --disable-autodetect --enable-zlib --disable-shared --enable-static --enable-pic"
EXE=""
STRIP=strip
VPX_TARGET=""
CROSS=""

case "$TARGET" in
  darwin-arm64)
    PLATFORM="--enable-videotoolbox --enable-audiotoolbox --enable-iconv --extra-libs=-liconv --enable-bzlib --extra-cflags=-mmacosx-version-min=11.0 --extra-ldflags=-mmacosx-version-min=11.0"
    VIDEO_ENCODERS="h264_videotoolbox"
    ;;
  darwin-x64)
    # 在 Apple 芯片的 Mac 上交叉编译；本机没有 nasm 时关掉 x86 汇编（解码慢一些，功能不变）
    X86ASM=$(command -v nasm >/dev/null 2>&1 && echo "" || echo "--disable-x86asm")
    PLATFORM="--arch=x86_64 --target-os=darwin --enable-cross-compile --cc=clang\ -arch\ x86_64 $X86ASM --enable-videotoolbox --enable-audiotoolbox --enable-iconv --extra-libs=-liconv --enable-bzlib --extra-cflags=-mmacosx-version-min=10.15 --extra-ldflags=-mmacosx-version-min=10.15"
    VIDEO_ENCODERS="h264_videotoolbox"
    ;;
  linux-x64)
    # --disable-iconv：glibc 的 iconv 要在运行时加载转换模块，静态链接的程序里一调用就崩（读 TS 文件的节目名时会用到）
    VPX_TARGET=x86_64-linux-gcc
    PLATFORM="--enable-libvpx --disable-iconv --extra-cflags=-I$DEPS/include --extra-ldflags=-L$DEPS/lib\ -static --extra-libs=-lm\ -lpthread"
    VIDEO_ENCODERS="libvpx_vp9"
    ;;
  linux-arm64)
    VPX_TARGET=arm64-linux-gcc
    CROSS=aarch64-linux-gnu-
    STRIP=${CROSS}strip
    PLATFORM="--arch=aarch64 --target-os=linux --enable-cross-compile --cross-prefix=$CROSS --enable-libvpx --disable-iconv --extra-cflags=-I$DEPS/include --extra-ldflags=-L$DEPS/lib\ -static --extra-libs=-lm\ -lpthread"
    VIDEO_ENCODERS="libvpx_vp9"
    ;;
  win32-x64)
    VPX_TARGET=x86_64-win64-gcc
    CROSS=x86_64-w64-mingw32-
    STRIP=${CROSS}strip
    EXE=.exe
    PLATFORM="--arch=x86_64 --target-os=mingw32 --enable-cross-compile --cross-prefix=$CROSS --enable-mediafoundation --enable-libvpx --extra-cflags=-I$DEPS/include --extra-ldflags=-L$DEPS/lib\ -static --extra-libs=-lpthread"
    VIDEO_ENCODERS="h264_mf,libvpx_vp9"
    ;;
  win32-arm64)
    VPX_TARGET=arm64-win64-gcc
    CROSS=aarch64-w64-mingw32-
    STRIP=${CROSS}strip
    EXE=.exe
    PATH="${LLVM_MINGW:?set LLVM_MINGW to the llvm-mingw directory}/bin:$PATH"
    export PATH
    PLATFORM="--arch=aarch64 --target-os=mingw32 --enable-cross-compile --cross-prefix=$CROSS --enable-mediafoundation --enable-libvpx --extra-cflags=-I$DEPS/include --extra-ldflags=-L$DEPS/lib\ -static --extra-libs=-lpthread"
    VIDEO_ENCODERS="h264_mf,libvpx_vp9"
    ;;
  *)
    echo "unknown target: $TARGET" >&2
    exit 2
    ;;
esac

# libvpx（只要 VP9 编码器；解码用 ffmpeg 自带的）和 Windows 上的 zlib：静态库，装进 $DEPS
if [ -n "$VPX_TARGET" ]; then
  VPX=$(cd "${LIBVPX_SRC:?set LIBVPX_SRC to the libvpx source directory}" && pwd)
  mkdir -p "$BUILD/vpx"
  (
    cd "$BUILD/vpx"
    CROSS=$CROSS "$VPX/configure" --target="$VPX_TARGET" --prefix="$DEPS" --disable-shared --enable-static --enable-pic \
      --disable-examples --disable-tools --disable-docs --disable-unit-tests --disable-vp8 --disable-vp9-decoder --enable-vp9-encoder \
      --enable-vp9-highbitdepth --enable-runtime-cpu-detect >configure.log 2>&1 || { tail -20 configure.log >&2; exit 1; }
    make -j"$JOBS" >make.log 2>&1 || { tail -30 make.log >&2; exit 1; }
    make install >>make.log 2>&1
  )
  case "$TARGET" in
    win32-*)
      Z=${ZLIB_SRC:?set ZLIB_SRC to the zlib source directory}
      cp -r "$Z" "$BUILD/zlib"
      (cd "$BUILD/zlib" && make -f win32/Makefile.gcc PREFIX="$CROSS" libz.a >make.log 2>&1 && cp libz.a "$DEPS/lib/" && cp zlib.h zconf.h "$DEPS/include/")
      ;;
  esac
fi

if [ "$MODE" = dev ]; then
  SELECT=""
else
  SELECT="--disable-ffprobe --disable-indevs --disable-outdevs \
    --disable-encoders --enable-encoder=$VIDEO_ENCODERS,aac,mjpeg,png,webvtt,pcm_s16le \
    --disable-muxers --enable-muxer=mp4,mov,webvtt,image2,image2pipe,mjpeg,null,pcm_s16le,wav,adts \
    --disable-filters --enable-filter=scale,format,fps,setpts,setsar,yadif,bwdif,transpose,hflip,vflip,crop,pad,thumbnail,select,null,copy,tonemap,colorspace,aresample,aformat,asetpts,anull,volume,pan,atrim,trim \
    --disable-protocols --enable-protocol=file,pipe"
fi

cd "$BUILD"
# libvpx 不经 pkg-config 找（交叉编译时它指向本机的库）：头文件和库的位置已经在 extra-cflags / extra-ldflags 里
# shellcheck disable=SC2086
eval "$SRC/configure" $COMMON $PLATFORM $SELECT >configure.log 2>&1 || { tail -30 ffbuild/config.log >&2; exit 1; }
grep -E "^License:" configure.log
make -j"$JOBS" >make.log 2>&1 || { tail -40 make.log >&2; exit 1; }

NAME=ffmpeg-$TARGET$([ "$MODE" = dev ] && echo "-dev" || echo "")$EXE
cp "ffmpeg$EXE" "$OUT/$NAME"
$STRIP "$OUT/$NAME" 2>/dev/null || true
[ "$MODE" = dev ] && cp ffprobe "$OUT/ffprobe-$TARGET-dev" && strip "$OUT/ffprobe-$TARGET-dev"
if [ "$MODE" != dev ]; then
  echo "size:   $(wc -c <"$OUT/$NAME" | tr -d ' ')"
  echo "sha256: $( (sha256sum "$OUT/$NAME" 2>/dev/null || shasum -a 256 "$OUT/$NAME") | cut -d' ' -f1)"
fi
echo "built $OUT/$NAME"
