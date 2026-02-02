import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';

/// Task CRUD操作を担当するRepository
///
/// 設計意図:
/// - 永続化ロジックをProviderから分離
/// - Hiveへの依存をこの層に閉じ込める
/// - 将来SQLite等への移行が容易

class TaskRepository {
  static const String _boxName = 'tasks';
  final Uuid _uuid = const Uuid();

  /// Taskが格納されたBox
  Box<Task> get _box => Hive.box<Task>(_boxName);

  /// Boxを開く（main.dartで呼び出し）
  static Future<void> openBox() async {
    await Hive.openBox<Task>(_boxName);
  }

  /// 全タスク取得（アーカイブ除外）
  List<Task> getActiveTasks() {
    return _box.values.where((task) => !task.isArchived).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// 全タスク取得（アーカイブ含む）
  List<Task> getAllTasks() {
    return _box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// IDでタスク取得
  Task? getTaskById(String id) {
    try {
      return _box.values.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  /// タスク作成
  Future<Task> createTask(String name) async {
    final task = Task(
      id: _uuid.v4(),
      name: name.trim(),
      createdAt: DateTime.now(),
      isArchived: false,
    );
    await _box.put(task.id, task);
    return task;
  }

  /// タスク名更新
  Future<void> updateTaskName(String id, String newName) async {
    final task = getTaskById(id);
    if (task != null) {
      task.name = newName.trim();
      await task.save();
    }
  }

  /// タスクメモ更新
  Future<void> updateTaskMemo(String id, String newMemo) async {
    final task = getTaskById(id);
    if (task != null) {
      task.memo = newMemo.trim();
      await task.save();
    }
  }

  /// タスクをアーカイブ（論理削除）
  Future<void> archiveTask(String id) async {
    final task = getTaskById(id);
    if (task != null) {
      task.isArchived = true;
      await task.save();
    }
  }

  /// アーカイブ解除
  Future<void> unarchiveTask(String id) async {
    final task = getTaskById(id);
    if (task != null) {
      task.isArchived = false;
      await task.save();
    }
  }
}
