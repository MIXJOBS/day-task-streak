# Flutter環境構築ガイド

day-task-streak プロジェクト開発のための環境構築手順です。

---

## 1. Flutter SDKのインストール

### Windows

```powershell
# 1. Flutter SDKをダウンロード
# https://docs.flutter.dev/get-started/install/windows にアクセス
# 「flutter_windows_x.x.x-stable.zip」をダウンロード

# 2. 解凍して配置（例: C:\flutter）
# ZIPを解凍 → C:\flutter に配置

# 3. PATHに追加
# システム環境変数 → Path → 新規 → C:\flutter\bin を追加

# 4. 確認
flutter --version
```

**確認ポイント:**
```
Flutter 3.x.x • channel stable
```
が表示されればOK

### Mac

```bash
# Homebrewでインストール（推奨）
brew install --cask flutter

# または手動でダウンロード
# https://docs.flutter.dev/get-started/install/macos

# 確認
flutter --version
```

---

## 2. Android Studioのセットアップ

### インストール

1. [Android Studio公式サイト](https://developer.android.com/studio)からダウンロード
2. インストーラーを実行
3. 初回起動時に「Standard」でセットアップ

### 必要なコンポーネント

Android Studioを起動後:
1. **Settings** → **Plugins** → **Flutter** をインストール（Dartも自動で入る）
2. **Settings** → **SDK Manager** → **SDK Tools** タブ:
   - ✅ Android SDK Command-line Tools
   - ✅ Android SDK Build-Tools
   - ✅ Android SDK Platform-Tools

### Androidライセンス同意

```powershell
flutter doctor --android-licenses
# 全て「y」で同意
```

---

## 3. エミュレータの作成

### Android エミュレータ

1. Android Studio → **Device Manager** → **Create device**
2. **Phone** → **Pixel 6** など選択 → **Next**
3. **System Image**: 最新のAPI（例: API 34）をダウンロード → **Next**
4. 名前を付けて **Finish**

### エミュレータ起動

```powershell
# 利用可能なエミュレータ一覧
flutter emulators

# 起動（名前は上記コマンドで確認）
flutter emulators --launch Pixel_6_API_34
```

### 実機を使う場合（Android）

1. スマホの **設定** → **開発者向けオプション** を有効化
   - 設定 → 端末情報 → ビルド番号を7回タップ
2. **USBデバッグ** をON
3. PCにUSB接続 → デバッグ許可

```powershell
# 接続確認
flutter devices
```

---

## 4. Xcode（Mac only / iOS開発用）

### インストール

```bash
# App StoreからXcodeをインストール
# または
xcode-select --install

# ライセンス同意
sudo xcodebuild -license accept
```

### iOSシミュレータ起動

```bash
open -a Simulator
```

---

## 5. flutter doctor で環境確認

```powershell
flutter doctor -v
```

### 期待される出力（Windows）

```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Windows Version (Windows 10/11)
[✓] Android toolchain - develop for Android devices
[✓] Chrome - develop for the web
[✓] Visual Studio - develop Windows apps (optional)
[✓] Android Studio
[✓] VS Code (optional)
[✓] Connected device (1 available)
```

### よくあるエラーと対処

| エラー | 原因 | 対処法 |
|--------|------|--------|
| `cmdline-tools component is missing` | Android SDK Command-line Toolsがない | Android Studio SDK Managerでインストール |
| `Android license status unknown` | ライセンス未同意 | `flutter doctor --android-licenses` |
| `Unable to locate Android SDK` | SDKパス未設定 | `flutter config --android-sdk <path>` |
| `No devices available` | エミュレータ/実機未接続 | エミュレータ起動 or USB接続 |
| `JAVA_HOME is not set` | JDK未インストール | Android Studio付属のJDKを使用（通常は不要） |

---

## 6. プロジェクト作成

```powershell
# プロジェクトディレクトリへ移動
cd C:\Users\mixjo\OneDrive\Documents\antiguravity_project\day-task-streak

# Flutterプロジェクト作成
flutter create day_task_streak

# 作成されたディレクトリへ移動
cd day_task_streak
```

**確認ポイント:**
- `lib/main.dart` が存在する
- `pubspec.yaml` が存在する

---

## 7. 起動確認

```powershell
# エミュレータが起動していることを確認
flutter devices

# アプリ実行
flutter run
```

**確認ポイント:**
- エミュレータに「Flutter Demo Home Page」と表示される
- カウンターボタンが動作する

### ホットリロード

アプリ実行中にコードを変更し、ターミナルで `r` を押すと即座に反映されます。

---

## トラブルシューティング

### PowerShellでflutterコマンドが認識されない

PATHが反映されていない。新しいPowerShellウィンドウを開くか:
```powershell
$env:Path += ";C:\flutter\bin"
```

### Gradleビルドが遅い/失敗する

初回は時間がかかります（5-10分）。失敗時:
```powershell
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### VS Codeで開発する場合

1. VS Code起動
2. 拡張機能「Flutter」をインストール
3. プロジェクトフォルダを開く
4. F5 または Debug → Start Debugging

---

## 次のステップ

環境構築が完了したら、以下のコマンドで依存パッケージを追加します:

```powershell
flutter pub add hive hive_flutter provider uuid table_calendar
flutter pub add dev:hive_generator dev:build_runner
```

その後、実装に進みます！
