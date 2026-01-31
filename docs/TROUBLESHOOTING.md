# つまずきやすいポイントと回避策

Flutter / Hive 開発でよくあるエラーとその対処法をまとめました。

---

## 1. Hive関連

### 1.1 `Hive.initFlutter()` を呼んでいない

**エラー:**
```
HiveError: The box "tasks" has not been opened yet.
```

**原因:** `main.dart` で Hive の初期化を忘れている

**対処:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();  // これを忘れない！
  // ...
}
```

---

### 1.2 TypeAdapter を登録していない

**エラー:**
```
HiveError: Cannot write, unknown type: Task.
```

**原因:** モデルの TypeAdapter を Hive に登録していない

**対処:**
```dart
Hive.registerAdapter(TaskAdapter());
Hive.registerAdapter(RecordAdapter());

await Hive.openBox<Task>('tasks');
```

**注意:** `registerAdapter` は `openBox` より前に呼ぶこと！

---

### 1.3 Box を開いていない

**エラー:**
```
HiveError: Box not found. Did you forget to call Hive.openBox()?
```

**対処:**
```dart
await Hive.openBox<Task>('tasks');
await Hive.openBox<Record>('records');
```

---

## 2. 日付処理関連

### 2.1 同じ日なのに別日と判定される

**原因:** `DateTime` の時刻部分が異なる

**悪い例:**
```dart
// 同じ日でも時刻が違うと false になる
DateTime.now() == DateTime.now()  // false!
```

**対処:** 日付キー（YYYY-MM-DD 文字列）で比較する
```dart
String toDateKey(DateTime dt) {
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

toDateKey(date1) == toDateKey(date2)  // true
```

---

### 2.2 タイムゾーン変更でデータが壊れる

**原因:** UTC と ローカル時刻の混在

**対処:** 
- 日付は常に文字列（YYYY-MM-DD）で保存
- 時刻情報は createdAt のみに使用
- 日付比較は必ず日付キーで行う

---

## 3. Provider関連

### 3.1 Provider.of が見つからない

**エラー:**
```
ProviderNotFoundException: Could not find the correct Provider<TaskProvider>
```

**原因:** Widget ツリーの上位に Provider がない

**対処:** `main.dart` または `app.dart` で Provider をラップ
```dart
ChangeNotifierProvider(
  create: (context) => TaskProvider()..loadTasks(),
  child: MaterialApp(...),
)
```

---

### 3.2 `notifyListeners()` を呼んでいない

**症状:** データは更新されているが画面が更新されない

**対処:** 状態変更後に必ず呼ぶ
```dart
void addTask(String name) {
  _tasks.add(task);
  notifyListeners();  // これを忘れない！
}
```

---

## 4. 非同期処理関連

### 4.1 `await` を忘れる

**症状:** データが保存されていない、タイミングがおかしい

**悪い例:**
```dart
void addTask(String name) {
  _box.put(id, task);  // await忘れ
  loadTasks();  // まだ保存されていない！
}
```

**対処:**
```dart
Future<void> addTask(String name) async {
  await _box.put(id, task);
  loadTasks();
}
```

---

### 4.2 `async` メソッドの戻り値を無視

**悪い例:**
```dart
onPressed: () {
  provider.addTask(name);  // Future を無視
}
```

**対処:**
```dart
onPressed: () async {
  await provider.addTask(name);
}
```

---

## 5. ビルド関連

### 5.1 `.g.dart` ファイルがない

**エラー:**
```
Target of URI doesn't exist: 'task.g.dart'.
```

**原因:** コード生成を実行していない

**対処:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

*注: このプロジェクトでは手動で .g.dart を作成済みなので、通常は不要です。*

---

### 5.2 `flutter pub get` の依存解決エラー

**対処:**
```bash
flutter clean
flutter pub get
```

---

## 6. エミュレータ関連

### 6.1 エミュレータが起動しない

**確認:**
```bash
flutter doctor -v
flutter emulators
```

**対処:**
- Android Studio → Device Manager でエミュレータを再作成
- Cold Boot（コールドブート）を試す

---

### 6.2 アプリが起動しない（Gradleエラー）

**対処:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

---

## デバッグのコツ

1. **`print()` を活用する**
   ```dart
   print('Task added: ${task.name}');
   ```

2. **Flutter DevTools を使う**
   ```bash
   flutter run
   # ターミナルに表示されるURLをブラウザで開く
   ```

3. **Hot Reload を活用する**
   - コード変更後、ターミナルで `r` を押す
   - 状態を保持したまま UI を更新

4. **Hot Restart**
   - ターミナルで `R`（大文字）
   - アプリを再起動（状態はリセット）
