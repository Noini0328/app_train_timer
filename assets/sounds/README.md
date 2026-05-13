# assets/sounds/README.md

稽古タイマー用サウンドファイル

このディレクトリに以下のmp3ファイルを配置してください：

- beep_start.mp3  : 本数開始音（長いピー）
- beep_short.mp3  : インターバル音（短いピー）
- beep_long.mp3   : 終了音（長いピーピー）

## サウンド生成例（ffmpegを使用）

```bash
# 開始音（1秒のビープ）
ffmpeg -f lavfi -i "sine=frequency=880:duration=1" beep_start.mp3

# 短いビープ（0.3秒）
ffmpeg -f lavfi -i "sine=frequency=660:duration=0.3" beep_short.mp3

# 終了音（2秒）
ffmpeg -f lavfi -i "sine=frequency=1100:duration=2" beep_long.mp3
```
