# 稽古用プログラムタイマー

武道・スポーツの稽古に使用するプログラムタイマーアプリです。

## 機能

- **本数設定**: 無限 または 1〜100本の繰り返し設定
- **タイマー設定**: 1行ずつ時間（分・秒）を設定、複数追加可能
- **ドラムロール**: Cupertinoスタイルのクルクル回すピッカー
- **ビープ音**: 本数開始時に「○本目　開始！」の通知 + 音
- **進捗リング**: 残り時間をビジュアルで確認
- **一時停止/再開/停止** 機能

## 画面構成

### タイマー画面（停止中）
- 設定サマリー（本数、タイマー数、1周の時間）
- スタートボタン

### タイマー画面（動作中）
- ○本目 表示
- 残り時間（進捗リング付き）
- 一時停止・停止ボタン

### 設定画面
- 本数設定（∞無限 〜 100本）
- タイマー設定（複数追加可、各タイマーに分・秒設定）

## セットアップ

### 必要環境
- Flutter SDK 3.10.0+
- Dart 3.0.0+
- Android Studio / Xcode

### インストール

```bash
cd keiko_timer
flutter pub get
flutter run
```

### サウンドファイルの追加

`assets/sounds/` ディレクトリに以下のファイルを配置してください：

| ファイル名 | 用途 |
|---|---|
| `beep_start.mp3` | 本数開始音（長いピー） |
| `beep_short.mp3` | インターバル音（短いピー） |
| `beep_long.mp3` | 終了音 |

#### ffmpegで生成する場合：

```bash
# 開始音（880Hz, 1秒）
ffmpeg -f lavfi -i "sine=frequency=880:duration=1" assets/sounds/beep_start.mp3

# 短いビープ（660Hz, 0.3秒）
ffmpeg -f lavfi -i "sine=frequency=660:duration=0.3" assets/sounds/beep_short.mp3

# 終了音（1100Hz, 2秒）
ffmpeg -f lavfi -i "sine=frequency=1100:duration=2" assets/sounds/beep_long.mp3
```

## ファイル構成

```
keiko_timer/
├── lib/
│   ├── main.dart                    # アプリエントリポイント・ホーム画面
│   ├── models/
│   │   ├── timer_controller.dart    # タイマー状態管理（ChangeNotifier）
│   │   └── timer_entry.dart        # タイマー設定データモデル
│   ├── screens/
│   │   ├── running_screen.dart     # タイマー動作中画面
│   │   └── settings_screen.dart   # 設定画面
│   ├── services/
│   │   └── sound_service.dart      # サウンド再生サービス
│   └── widgets/
│       ├── drum_roll_picker.dart   # 分・秒ドラムロールピッカー
│       └── timer_entry_card.dart  # タイマー設定カード
├── assets/
│   └── sounds/
│       ├── README.md               # サウンドファイル説明
│       ├── beep_start.mp3          # ★要配置
│       ├── beep_short.mp3          # ★要配置
│       └── beep_long.mp3           # ★要配置
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/example/keiko_timer/MainActivity.kt
├── ios/
│   └── Runner/
│       └── Info.plist
└── pubspec.yaml
```

## 依存パッケージ

| パッケージ | 用途 |
|---|---|
| `audioplayers ^6.0.0` | サウンド再生 |
| `provider ^6.1.1` | 状態管理 |
| `shared_preferences ^2.2.2` | 設定保存（拡張用） |

## ビルド

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```
