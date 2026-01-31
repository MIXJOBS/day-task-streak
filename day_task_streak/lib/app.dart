import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/task_list_screen.dart';

/// アプリのルート Widget
/// 
/// 設計意図:
/// - MaterialAppの設定を分離
/// - テーマ、ルーティング設定を集約

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TaskProvider()..loadTasks(),
      child: MaterialApp(
        title: 'day-task-streak',
        debugShowCheckedModeBanner: false,
        
        // テーマ設定
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        
        // ダークテーマ
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        
        // システム設定に従う
        themeMode: ThemeMode.system,
        
        // ホーム画面
        home: const TaskListScreen(),
      ),
    );
  }
}
