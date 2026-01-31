import 'package:hive/hive.dart';

part 'record.g.dart';

/// 継続記録モデル
/// 
/// 設計意図:
/// - (taskId, date)の組み合わせで一意性を担保
/// - dateは YYYY-MM-DD 形式の文字列（タイムゾーン問題回避）
/// - Recordのキーは "${taskId}_${date}" 形式

@HiveType(typeId: 1)
class Record extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String taskId;

  @HiveField(2)
  final String date; // YYYY-MM-DD 形式

  @HiveField(3)
  final DateTime createdAt;

  Record({
    required this.id,
    required this.taskId,
    required this.date,
    required this.createdAt,
  });

  /// ユニークキー: "${taskId}_${date}"
  /// Hiveでの重複チェックと保存に使用
  String get recordKey => '${taskId}_$date';

  @override
  String toString() => 'Record(taskId: $taskId, date: $date)';
}
