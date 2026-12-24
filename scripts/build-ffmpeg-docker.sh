#!/bin/sh
# 在一台 x64 的 Linux 机器上用 docker 构建 Linux 和 Windows 的 ffmpeg（见 build-ffmpeg.sh）。
#
#   scripts/build-ffmpeg-docker.sh <工作目录> [目标...]      默认四个：linux-x64 linux-arm64 win32-x64 win32-arm64
#
# 工作目录里先放好解开的源码：ffmpeg-<版本>/、libvpx-<版本>/、zlib-<版本>/；要 win32-arm64 时还要 llvm-mingw-*/
# （https://github.com/mstorsjo/llvm-mingw 的 ubuntu x86_64 发布包）。产物在 <工作目录>/out/。
set -eu
WORK=$(cd "$1" && pwd)
shift
[ $# -gt 0 ] || set -- linux-x64 linux-arm64 win32-x64 win32-arm64
HERE=$(cd "$(dirname "$0")" && pwd)
[ "$HERE" = "$WORK" ] || cp "$HERE/build-ffmpeg.sh" "$WORK/build-ffmpeg.sh"
docker run --rm -v "$WORK:/work" ubuntu:24.04 sh -c '
  set -eu
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq >/dev/null
  apt-get install -y -qq --no-install-recommends build-essential nasm yasm pkg-config perl diffutils ca-certificates \
    zlib1g-dev gcc-aarch64-linux-gnu g++-aarch64-linux-gnu libc6-dev-arm64-cross mingw-w64 >/dev/null
  # 交叉编译 arm64 时要 arm64 的静态 zlib：从源码编一份
  cd /work
  export LIBVPX_SRC=$(ls -d /work/libvpx-*/ | head -1) ZLIB_SRC=$(ls -d /work/zlib-*/ | head -1)
  export LLVM_MINGW=$(ls -d /work/llvm-mingw-*/ 2>/dev/null | head -1)
  for target in "$@"; do
    echo "== $target"
    if [ "$target" = linux-arm64 ]; then
      rm -rf /tmp/zarm && cp -r "$ZLIB_SRC" /tmp/zarm && (cd /tmp/zarm && CHOST=aarch64-linux-gnu ./configure --static --prefix=/usr/aarch64-linux-gnu >/dev/null && make -j8 >/dev/null && make install >/dev/null)
    fi
    sh /work/build-ffmpeg.sh "$(ls -d /work/ffmpeg-*/ | head -1)" "$target" /work/out
  done
  chown -R '"$(id -u):$(id -g)"' /work/out
' sh "$@"
