import 'package:flutter/material.dart';
import '../models/task.dart';

/// タスク一覧のリストアイテム
/// 
/// 表示内容:
/// - タスク名
/// - 今日の達成状態（アイコン）
/// - 連続日数（streak）

class TaskListItem extends StatelessWidget {
  final Task task;
  final bool isCompletedToday;
  final int streak;
  final VoidCallback onTap;

  const TaskListItem({
    super.key,
    required this.task,
    required this.isCompletedToday,
    required this.streak,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          isCompletedToday ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isCompletedToday ? Colors.green : Colors.grey,
          size: 32,
        ),
        title: Text(
          task.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: isCompletedToday ? TextDecoration.none : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 連続日数（streak）
            if (streak > 0) ...[
              Icon(
                Icons.local_fire_department,
                color: Colors.orange.shade400,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
            ],
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
