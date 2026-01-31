# day-task-streak

**継続を可視化する**習慣トラッキングアプリ（MVP）

---

## 🎯 コンセプト

タスクを「完了」ではなく「**継続**」として扱う。

- ✅ 続けている事実を記録
- 🔥 連続日数（ストリーク）で可視化
- 📅 カレンダーで振り返り

---

## 📱 機能（MVP）

| 機能 | 説明 |
|------|------|
| タスク管理 | 追加・編集・アーカイブ |
| 継続記録 | 当日分のみ1タップで記録 |
| ストリーク | 連続日数を自動計算 |
| カレンダー | 達成日を視覚的に表示 |

---

## 🛠 技術スタック

| カテゴリ | 技術 |
|----------|------|
| Framework | Flutter 3.x |
| Database | Hive（ローカル） |
| State | Provider |
| Calendar | table_calendar |

---

## 📂 プロジェクト構成

```
lib/
├── main.dart           # エントリポイント
├── app.dart            # MaterialApp設定
├── models/             # Task, Record
├── repositories/       # データアクセス層
├── providers/          # 状態管理
├── screens/            # 3画面（一覧/詳細/カレンダー）
├── widgets/            # 再利用コンポーネント
└── utils/              # 日付ユーティリティ
```

---

## 🚀 セットアップ

```bash
# 依存関係インストール
flutter pub get

# 実行
flutter run -d chrome    # Web
flutter run -d windows   # Windows
flutter run              # エミュレータ
```

---

## 📋 今後の予定

- [ ] 週次・カスタム頻度への対応
- [ ] 通知（リマインダー）機能
- [ ] データエクスポート
- [ ] ダークモード切替

---

## 📄 ライセンス

MIT

---

## 🙋 作者

学習目的の個人開発プロジェクトです。
