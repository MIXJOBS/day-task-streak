import 'package:hive/hive.dart';

part 'task.g.dart';

/// タスク（習慣）モデル
/// 
/// 設計意図:
/// - isArchivedで論理削除（履歴を守る）
/// - createdAtで作成順ソートが可能

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  bool isArchived;

  Task({
    required this.id,
    required this.name,
    required this.createdAt,
    this.isArchived = false,
  });

  /// タスクをアーカイブ（論理削除）
  void archive() {
    isArchived = true;
    save();
  }

  /// アーカイブを解除
  void unarchive() {
    isArchived = false;
    save();
  }

  /// 名前を更新
  void updateName(String newName) {
    name = newName;
    save();
  }

  @override
  String toString() => 'Task(id: $id, name: $name, isArchived: $isArchived)';
}
