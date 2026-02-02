import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';
import '../repositories/record_repository.dart';

/// アプリ全体の状態管理
///
/// 設計意図:
/// - Providerは「薄く」保ち、ロジックはRepositoryに委譲
/// - 状態変更時にnotifyListeners()で画面を更新
/// - 将来Riverpod等への移行が容易

class TaskProvider extends ChangeNotifier {
  final TaskRepository _taskRepository;
  final RecordRepository _recordRepository;

  List<Task> _tasks = [];

  TaskProvider({
    TaskRepository? taskRepository,
    RecordRepository? recordRepository,
  })  : _taskRepository = taskRepository ?? TaskRepository(),
        _recordRepository = recordRepository ?? RecordRepository();

  /// アクティブなタスク一覧
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// 初期化（main.dartで呼び出し）
  void loadTasks() {
    _tasks = _taskRepository.getActiveTasks();
    notifyListeners();
  }

  /// タスク追加
  Future<void> addTask(String name) async {
    if (name.trim().isEmpty) return;
    await _taskRepository.createTask(name);
    loadTasks();
  }

  /// タスク名更新
  Future<void> updateTaskName(String taskId, String newName) async {
    if (newName.trim().isEmpty) return;
    await _taskRepository.updateTaskName(taskId, newName);
    loadTasks();
  }

  /// タスクメモ更新
  Future<void> updateTaskMemo(String taskId, String newMemo) async {
    await _taskRepository.updateTaskMemo(taskId, newMemo);
    notifyListeners();
  }

  /// タスクをアーカイブ（論理削除）
  Future<void> archiveTask(String taskId) async {
    await _taskRepository.archiveTask(taskId);
    loadTasks();
  }

  /// 継続を記録
  Future<bool> recordCompletion(String taskId) async {
    final success = await _recordRepository.recordCompletion(taskId);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  /// 当日の記録を取り消し
  Future<bool> cancelTodayRecord(String taskId) async {
    final success = await _recordRepository.cancelTodayRecord(taskId);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  /// 今日達成済みか確認
  bool isCompletedToday(String taskId) {
    return _recordRepository.isCompletedToday(taskId);
  }

  /// 連続日数を取得
  int getStreak(String taskId) {
    return _recordRepository.calculateStreak(taskId);
  }

  /// 総継続日数を取得
  int getTotalDays(String taskId) {
    return _recordRepository.calculateTotalDays(taskId);
  }

  /// 達成日一覧を取得（カレンダー用）
  List<DateTime> getCompletedDates(String taskId) {
    return _recordRepository.getCompletedDatesAsDateTime(taskId);
  }

  /// IDでタスク取得
  Task? getTaskById(String taskId) {
    return _taskRepository.getTaskById(taskId);
  }
}
