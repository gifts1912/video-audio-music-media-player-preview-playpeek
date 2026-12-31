# Video Player & Audio Player · PlayPeek (`dsh-video-audio-music-media-player-preview-playpeek`)

Click a video or audio file in the file list to open it in the right sidebar, then press play. Try 5 files for free, then pay ¥39.9 once for lifetime access. Built-in examples do not count.

- **Files it opens**: MP4, MOV, M4V, WebM, MKV, AVI, WMV, FLV, MPG, 3GP, OGV, RMVB, VOB, M2TS and more video; MP3, WAV, FLAC, OGG, M4A, AAC, WMA, Opus, AIFF, APE, AMR, AC3 and more audio. `.ts` is also the TypeScript source suffix, so source code still opens as code; when a `.ts` file really is a video, it opens in the player.
- **Formats the browser can play are played directly**, read on demand, so a file of several gigabytes is never loaded into memory.
- **Formats it cannot play** (AVI, WMV, FLV, RMVB, APE, WMA and others) are converted on the fly by ffmpeg on your computer, and you can still drag the progress bar. ffmpeg is installed together with the plugin (one build each for Mac, Windows and Linux): nothing to download or set up.
- **While playing**: speed (0.5x to 3x), volume, full screen, external subtitles (SRT, VTT, ASS with the same name) and embedded text subtitles, audio track switching, saving the current frame as a PNG next to the video, and file info (duration, resolution, codecs, bitrate).
- **Audio**: cover art, title, artist and a waveform you can click to seek.
- Switch to another tab and come back: it picks up where you left off.
- Click "Open player" in the welcome hint or select PlayPeek in a new sidebar tab. Choose “Open video or audio” or drop files to create a session playlist of up to 20 items. For transcoding or sidecar subtitles, use Compatibility mode or Workspace files.

**Limits**: bitmap subtitles (Blu-ray PGS, DVD) cannot be shown; DRM-protected files cannot be played; whether HEVC (H.265) video plays directly depends on hardware decoding on this computer, and it is transcoded otherwise.

**Privacy**: files are read only by the player page on your own computer and are never uploaded. Like the other Yunfan plugins, PlayPeek sends anonymous usage counts (event names only, no file names or contents) and fetches the list of recommended plugins; `DO_NOT_TRACK=1` turns both off.

Website: https://zhiyuanv.com/playpeek.html

To see the built-in sample first, click “+” in the right sidebar and pick the **PlayPeek** card.
