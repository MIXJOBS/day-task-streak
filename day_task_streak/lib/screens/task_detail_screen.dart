import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'task_calendar_screen.dart';

/// 個別タスク画面
///
/// 機能:
/// - タスク名表示（編集可能）
/// - 今日の達成状態表示
/// - 継続を記録ボタン
/// - 当日取り消しボタン
/// - 連続日数 / 総継続日数
/// - メモ入力（自動保存）
/// - カレンダー遷移

class TaskDetailScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _memoController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _memoController = TextEditingController();
  }

  @override
  void dispose() {
    _memoController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// メモ変更時のデバウンス保存（1秒待機）
  void _onMemoChanged(String value, TaskProvider provider) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      provider.updateTaskMemo(widget.taskId, value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        final task = provider.getTaskById(widget.taskId);

        // メモコントローラーの初期化（taskが変わった時のみ）
        if (task != null && _memoController.text != (task.memo ?? '')) {
          _memoController.text = task.memo ?? '';
        }

        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('エラー')),
            body: const Center(child: Text('タスクが見つかりません')),
          );
        }

        final isCompletedToday = provider.isCompletedToday(widget.taskId);
        final streak = provider.getStreak(widget.taskId);
        final totalDays = provider.getTotalDays(widget.taskId);

        return Scaffold(
          appBar: AppBar(
            title: Text(task.name),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            actions: [
              // タスク名編集
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditNameDialog(context, task),
              ),
              // アーカイブ
              IconButton(
                icon: const Icon(Icons.archive),
                onPressed: () => _showArchiveConfirmDialog(context, provider),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 今日の状態カード
                _buildStatusCard(context, isCompletedToday),

                const SizedBox(height: 24),

                // 継続記録ボタン または 取り消しボタン
                if (!isCompletedToday)
                  _buildRecordButton(context, provider)
                else
                  _buildCancelButton(context, provider),

                const SizedBox(height: 32),

                // 統計情報
                _buildStatsSection(streak, totalDays),

                const SizedBox(height: 24),

                // メモ入力欄
                _buildMemoSection(context, provider),

                const Spacer(),

                // カレンダー遷移ボタン
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TaskCalendarScreen(
                          taskId: taskId,
                          taskName: task.name,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('カレンダーを見る'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 今日の状態カード
  Widget _buildStatusCard(BuildContext context, bool isCompletedToday) {
    return Card(
      color: isCompletedToday ? Colors.green.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              isCompletedToday
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 64,
              color: isCompletedToday ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 12),
            Text(
              isCompletedToday ? '今日は達成済み！' : 'まだ記録していません',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isCompletedToday
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 継続記録ボタン
  Widget _buildRecordButton(BuildContext context, TaskProvider provider) {
    return FilledButton.icon(
      onPressed: () async {
        final success = await provider.recordCompletion(widget.taskId);
        if (success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('継続を記録しました！'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      icon: const Icon(Icons.add_task),
      label: const Text('継続を記録する'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        textStyle: const TextStyle(fontSize: 18),
      ),
    );
  }

  /// 当日取り消しボタン
  Widget _buildCancelButton(BuildContext context, TaskProvider provider) {
    return OutlinedButton.icon(
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('取り消し確認'),
            content: const Text('今日の記録を取り消しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('いいえ'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('取り消す'),
              ),
            ],
          ),
        );

        if (confirm == true) {
          final success = await provider.cancelTodayRecord(widget.taskId);
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('今日の記録を取り消しました'),
              ),
            );
          }
        }
      },
      icon: const Icon(Icons.undo),
      label: const Text('今日の記録を取り消す'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        foregroundColor: Colors.grey.shade700,
      ),
    );
  }

  /// 統計セクション
  Widget _buildStatsSection(int streak, int totalDays) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.local_fire_department,
            iconColor: Colors.orange,
            label: '連続日数',
            value: '$streak日',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.calendar_today,
            iconColor: Colors.blue,
            label: '総継続日数',
            value: '$totalDays日',
          ),
        ),
      ],
    );
  }

  /// 統計カード
  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: iconColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// メモ入力セクション
  Widget _buildMemoSection(BuildContext context, TaskProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.note_alt_outlined,
                    size: 20, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  'メモ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _memoController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'メモを入力...',
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.all(12),
                hintStyle: TextStyle(color: Colors.grey.shade400),
              ),
              onChanged: (value) => _onMemoChanged(value, provider),
            ),
            const SizedBox(height: 8),
            Text(
              '自動保存されます',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// タスク名編集ダイアログ
  void _showEditNameDialog(BuildContext context, Task task) {
    final controller = TextEditingController(text: task.name);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('タスク名を編集'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'タスク名を入力',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () {
                final newName = controller.text;
                if (newName.trim().isNotEmpty) {
                  context.read<TaskProvider>().updateTaskName(task.id, newName);
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  /// アーカイブ確認ダイアログ
  void _showArchiveConfirmDialog(BuildContext context, TaskProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('アーカイブ確認'),
          content: const Text('このタスクをアーカイブしますか？\n（記録は保持されます）'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () {
                provider.archiveTask(widget.taskId);
                Navigator.pop(dialogContext);
                Navigator.pop(context); // 一覧に戻る
              },
              child: const Text('アーカイブ'),
            ),
          ],
        );
      },
    );
  }
}
