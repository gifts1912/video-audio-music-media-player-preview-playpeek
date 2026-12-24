# Video Player & Audio Player · PlayPeek

Video player and audio player for the sidebar: open and play MP4, MKV, AVI, WMV, FLV, MP3, FLAC and WMA files. A media player and music player with video preview, subtitles, speed and frame capture. ffmpeg included. Local only.

![PlayPeek in the DeepSeek Harness sidebar](packages/harness/screenshots/02-play-en.png)

## Install

```bash
dsh plugin --profile web add dsh-video-audio-music-media-player-preview-playpeek
```

Desktop app: replace `web` with `desktop`, or search for `PlayPeek` in the plugin market.

## What it does

Click a video or audio file in the file list to open it in the right sidebar, then press play. Free.

- **Files it opens**: MP4, MOV, M4V, WebM, MKV, AVI, WMV, FLV, MPG, 3GP, OGV, RMVB, VOB, M2TS and more video; MP3, WAV, FLAC, OGG, M4A, AAC, WMA, Opus, AIFF, APE, AMR, AC3 and more audio. `.ts` is also the TypeScript source suffix, so source code still opens as code; when a `.ts` file really is a video, it opens in the player.
- **Formats the browser can play are played directly**, read on demand, so a file of several gigabytes is never loaded into memory.
- **Formats it cannot play** (AVI, WMV, FLV, RMVB, APE, WMA and others) are converted on the fly by ffmpeg on your computer, and you can still drag the progress bar. ffmpeg is installed together with the plugin (one build each for Mac, Windows and Linux): nothing to download or set up.
- **While playing**: speed (0.5x to 3x), volume, full screen, external subtitles (SRT, VTT, ASS with the same name) and embedded text subtitles, audio track switching, saving the current frame as a PNG next to the video, and file info (duration, resolution, codecs, bitrate).
- **Audio**: cover art, title, artist and a waveform you can click to seek.
- Switch to another tab and come back: it picks up where you left off.
- No file at hand? Click "Try the example" in the hint at the bottom right.

**Limits**: bitmap subtitles (Blu-ray PGS, DVD) cannot be shown; DRM-protected files cannot be played; whether HEVC (H.265) video plays directly depends on hardware decoding on this computer, and it is transcoded otherwise.

**Privacy**: files are read only by the player page on your own computer and are never uploaded. Like the other Yunfan plugins, PlayPeek sends anonymous usage counts (event names only, no file names or contents) and fetches the list of recommended plugins; `DO_NOT_TRACK=1` turns both off.

Website: https://zhiyuanv.com/playpeek.html

## Rebuilding ffmpeg

The `playpeek-ffmpeg-*` packages contain unmodified FFmpeg 9.1 built under LGPL-2.1-or-later. The build scripts are in [`scripts`](scripts).

## 视频播放器与音乐播放器 · PlayPeek

视频播放器与音乐播放器：本地视频、音频在右侧栏就能播放，全格式音视频播放器，MP4、MKV、AVI、WMV、MP3、FLAC都支持，自带ffmpeg，装完即用。视频预览支持外挂字幕、倍速、视频截图，音频播放器带封面。不上传。

![DeepSeek Harness 侧栏里的 PlayPeek](packages/harness/screenshots/01-play-zh.png)

安装：`dsh plugin --profile web add dsh-video-audio-music-media-player-preview-playpeek`（桌面版把 `web` 换成 `desktop`，或在插件市场搜索 PlayPeek）。

在文件列表里点一个视频或音频文件，它在右侧栏打开，点播放键开始。免费。

- **认领的文件**：MP4、MOV、M4V、WebM、MKV、AVI、WMV、FLV、MPG、3GP、OGV、RMVB、VOB、M2TS 等视频；MP3、WAV、FLAC、OGG、M4A、AAC、WMA、Opus、AIFF、APE、AMR、AC3 等音频。`.ts` 同时是 TypeScript 源码的后缀，源码仍按代码打开；真的是视频时用播放器打开。
- **浏览器能播的直接播**，按需读取，几个 G 的文件也不会整个读进内存。
- **浏览器播不了的**（AVI、WMV、FLV、RMVB、APE、WMA 等）由本机的 ffmpeg 边转边播，可以拖进度条。ffmpeg 随插件一起装好（Mac、Windows、Linux 各有对应的一份），不用下载、不用配置。
- **播放时**：倍速（0.5 到 3 倍）、音量、全屏、外挂字幕（同名的 SRT、VTT、ASS）和内嵌文字字幕、音轨切换、截取当前帧（存成 PNG 放在视频旁边）、文件信息（时长、分辨率、编码、码率）。
- **音频**：封面、标题、歌手和可以点着跳转的波形。
- 切到别的标签页再回来，从上次的位置接着播。
- 没有文件也可以试：右下角的提示里点“体验示例”。

**边界**：图形字幕（蓝光 PGS、DVD 字幕）显示不了；受版权保护（DRM）的文件播不了；HEVC（H.265）视频能否直接播取决于这台电脑有没有硬件解码，不能时自动改为转码。

**隐私**：文件只由本机上的播放页读取，不上传。和其他云帆插件一样，PlayPeek 会发送匿名使用计数（只有事件名，没有文件名和内容），并获取推荐插件的清单；设置 `DO_NOT_TRACK=1` 可以都关掉。

官网：https://zhiyuanv.com/playpeek.html
