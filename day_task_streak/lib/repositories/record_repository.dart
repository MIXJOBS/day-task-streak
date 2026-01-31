import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/record.dart';
import '../utils/date_key.dart';

/// Record操作を担当するRepository
/// 
/// 設計意図:
/// - (taskId, date)の一意性をrecordKeyで担保
/// - 当日のみ記録可能のバリデーション
/// - ストリーク計算のロジックもここに配置

class RecordRepository {
  static const String _boxName = 'records';
  final Uuid _uuid = const Uuid();

  /// Recordが格納されたBox
  Box<Record> get _box => Hive.box<Record>(_boxName);

  /// Boxを開く（main.dartで呼び出し）
  static Future<void> openBox() async {
    await Hive.openBox<Record>(_boxName);
  }

  /// タスクの全記録を取得（日付降順）
  List<Record> getRecordsForTask(String taskId) {
    return _box.values
        .where((record) => record.taskId == taskId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // 新しい順
  }

  /// 特定日の記録があるか確認
  bool hasRecordForDate(String taskId, String dateKey) {
    final recordKey = '${taskId}_$dateKey';
    return _box.containsKey(recordKey);
  }

  /// 今日達成済みか確認
  bool isCompletedToday(String taskId) {
    return hasRecordForDate(taskId, getTodayKey());
  }

  /// 継続を記録（当日のみ）
  /// 
  /// 戻り値: 成功時true、既に記録済みの場合false
  Future<bool> recordCompletion(String taskId) async {
    final todayKey = getTodayKey();
    final recordKey = '${taskId}_$todayKey';

    // 重複チェック
    if (_box.containsKey(recordKey)) {
      return false; // 既に記録済み
    }

    final record = Record(
      id: _uuid.v4(),
      taskId: taskId,
      date: todayKey,
      createdAt: DateTime.now(),
    );

    await _box.put(recordKey, record);
    return true;
  }

  /// 当日の記録を取り消し
  /// 
  /// 戻り値: 成功時true、記録がない場合false
  Future<bool> cancelTodayRecord(String taskId) async {
    final todayKey = getTodayKey();
    final recordKey = '${taskId}_$todayKey';

    if (!_box.containsKey(recordKey)) {
      return false; // 記録がない
    }

    await _box.delete(recordKey);
    return true;
  }

  /// 連続日数（streak）を計算
  /// 
  /// ロジック:
  /// 1. 今日が達成済みなら今日から遡る
  /// 2. 未達成なら昨日から遡る
  /// 3. 連続している日数をカウント
  int calculateStreak(String taskId) {
    final todayKey = getTodayKey();
    final yesterdayKey = getYesterdayKey();

    // 今日達成済みなら今日から、未達成なら昨日からカウント開始
    String checkDate;
    if (hasRecordForDate(taskId, todayKey)) {
      checkDate = todayKey;
    } else if (hasRecordForDate(taskId, yesterdayKey)) {
      checkDate = yesterdayKey;
    } else {
      return 0; // 連続なし
    }

    int streak = 0;
    DateTime current = fromDateKey(checkDate);

    while (hasRecordForDate(taskId, toDateKey(current))) {
      streak++;
      current = current.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// 総継続日数（達成日の合計）
  int calculateTotalDays(String taskId) {
    return _box.values
        .where((record) => record.taskId == taskId)
        .length;
  }

  /// 特定月の達成日一覧を取得
  List<String> getCompletedDatesInMonth(String taskId, int year, int month) {
    final monthPrefix = '$year-${month.toString().padLeft(2, '0')}';
    return _box.values
        .where((record) =>
            record.taskId == taskId && record.date.startsWith(monthPrefix))
        .map((record) => record.date)
        .toList();
  }

  /// 達成日のDateTime一覧を取得（カレンダー表示用）
  List<DateTime> getCompletedDatesAsDateTime(String taskId) {
    return _box.values
        .where((record) => record.taskId == taskId)
        .map((record) => fromDateKey(record.date))
        .toList();
  }
}
