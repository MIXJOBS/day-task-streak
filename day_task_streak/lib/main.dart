import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/task.dart';
import 'models/record.dart';
import 'repositories/task_repository.dart';
import 'repositories/record_repository.dart';
import 'app.dart';

/// アプリケーションエントリポイント
/// 
/// 初期化手順:
/// 1. Flutter Widgetsバインディング初期化
/// 2. Hive初期化
/// 3. TypeAdapter登録
/// 4. Box（データ格納庫）を開く
/// 5. アプリ起動

void main() async {
  // Flutterバインディング初期化（Hive等を使う前に必要）
  WidgetsFlutterBinding.ensureInitialized();

  // Hive初期化
  await Hive.initFlutter();

  // TypeAdapter登録（モデルごとに必要）
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(RecordAdapter());

  // Boxを開く
  await TaskRepository.openBox();
  await RecordRepository.openBox();

  // アプリ起動
  runApp(const App());
}
