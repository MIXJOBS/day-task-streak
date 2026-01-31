import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/task_provider.dart';

/// タスクごとのカレンダー画面
/// 
/// 機能:
/// - 達成日を視覚的にマーカー表示
/// - 月移動可能
/// - 日付タップは無効（表示のみ）

class TaskCalendarScreen extends StatefulWidget {
  final String taskId;
  final String taskName;

  const TaskCalendarScreen({
    super.key,
    required this.taskId,
    required this.taskName,
  });

  @override
  State<TaskCalendarScreen> createState() => _TaskCalendarScreenState();
}

class _TaskCalendarScreenState extends State<TaskCalendarScreen> {
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.taskName} のカレンダー'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          final completedDates = provider.getCompletedDates(widget.taskId);

          // 達成日をSetに変換（高速検索用）
          final completedDateSet = completedDates
              .map((dt) => DateTime(dt.year, dt.month, dt.day))
              .toSet();

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime(2020, 1, 1),
                lastDay: DateTime(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,
                
                // 日付選択は無効（表示のみ）
                selectedDayPredicate: (day) => false,
                onDaySelected: null,
                
                // 月移動
                onPageChanged: (focusedDay) {
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },

                // カレンダースタイル
                calendarStyle: CalendarStyle(
                  // 今日のスタイル
                  todayDecoration: BoxDecoration(
                    color: Colors.blue.shade200,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  // 週末
                  weekendTextStyle: TextStyle(color: Colors.red.shade400),
                  // マーカー（達成日）
                  markerDecoration: BoxDecoration(
                    color: Colors.green.shade400,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 1,
                ),

                // ヘッダースタイル
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // 達成日にマーカーを表示
                eventLoader: (day) {
                  final normalizedDay = DateTime(day.year, day.month, day.day);
                  if (completedDateSet.contains(normalizedDay)) {
                    return ['completed'];
                  }
                  return [];
                },

                // カスタム日付ビルダー（達成日を強調）
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final normalizedDay = DateTime(day.year, day.month, day.day);
                    final isCompleted = completedDateSet.contains(normalizedDay);

                    if (isCompleted) {
                      return Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.green.shade400,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }
                    return null; // デフォルト表示
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 凡例
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem(
                      color: Colors.green.shade100,
                      borderColor: Colors.green.shade400,
                      label: '達成日',
                    ),
                    const SizedBox(width: 24),
                    _buildLegendItem(
                      color: Colors.blue.shade200,
                      borderColor: Colors.blue.shade200,
                      label: '今日',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 統計
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${provider.getStreak(widget.taskId)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            const Text('連続日数'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '${provider.getTotalDays(widget.taskId)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const Text('総継続日数'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// 凡例アイテム
  Widget _buildLegendItem({
    required Color color,
    required Color borderColor,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
