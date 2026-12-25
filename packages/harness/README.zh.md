# 视频播放器与音乐播放器 · PlayPeek（`dsh-video-audio-music-media-player-preview-playpeek`）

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

点右侧栏的“+”，再点 **PlayPeek** 卡片，可以先看内置示例。
