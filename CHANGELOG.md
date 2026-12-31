# Changelog

## 0.1.10 — 2026-12-31

区分起播和后续播放异常，增加长时间缓冲、跳转停滞、掉帧、字幕加载失败及提前结束的诊断。开启「帮助改进」后，插件会自动上报文件格式、大小区间和脱敏诊断信息，不上传文件内容、路径或链接。可随时在隐私设置中关闭。

## 0.1.9 — 2026-12-31

从 DeepSeek Harness 左侧栏直接打开 PlayPeek，在主区域使用，点“返回对话”即可回到会话。原来的右侧栏入口继续保留。 支持从本机选择和拖入音视频，改进首次播放、字幕和兼容打开体验。免费试用 5 次，之后 ¥39.9 一次买断，已有终身会员权益不变。

Open PlayPeek from the DeepSeek Harness left sidebar and return to chat from the main panel. The right sidebar remains available. Choose or drop local files, with improved first playback, subtitles and compatibility options. Five free uses, then CNY 39.90 for lifetime access. Existing lifetime access is unchanged.

## 0.1.8 — 2026-12-30

改进推荐反馈统计，区分卡片展示位置与实际可见时长，并遵循推荐偏好设置。

Improve recommendation feedback measurement, including which suggestions were visible and for how long. Respect the selected recommendation preference.

## 0.1.7 — 2026-12-30

更新公共组件，支持服务端配置相关工具推荐。

Update shared plugin components and support remotely configured related tools.

## 0.1.6 (2026-12-30)

- Show the product catalog once in the paid account panel. Keep the product website available before purchase and refresh the offer when the purchase dialog opens.

## 0.1.5 (2026-12-29)

- Try PlayPeek with 5 files for free. Unlock lifetime access for ¥19.9 with a one-time payment. Built-in demos do not count.
- PlayPeek 可免费试用 5 次，内置示例不计次。一次支付 ¥19.9 开通终身会员，无需续费。

## 0.1.4 (2026-12-29)

- Upgrade bilingual ASO display name, search keywords, real-UI documentation, and DeepSeek Harness integration metadata.

## 0.1.3 (2026-12-26)

- Billing & Account UI: Remove legacy 7-day refund copy and in-plugin refund button across web panels, paywall banners, and skill guides.

## 0.1.2 (2026-12-25)

- DeepSeek Harness: the "+" page in the right sidebar now has a card for this plugin that says what it does; a click opens the plugin.
- DeepSeek Harness: when a session moves into a Git worktree, the plugin follows it there.
- DeepSeek Harness: introductions from several Yunfan plugins now share one card that leaves by itself and shows in at most two starts, instead of a strip per plugin.

## 0.1.1 (2026-12-24)

- Clearer wording: a file you open waits for you to press play. Only the built-in example starts by itself, muted.

## 0.1.0 (2026-12-24)

- First version, for DeepSeek Harness. Free.
- Plays video and audio files in the right sidebar, including AVI, WMV, FLV, RMVB, APE and WMA, which browsers cannot play. ffmpeg is installed with the plugin.
- Subtitles, audio tracks, speed, full screen, frame capture, waveform and cover art.
