import 'package:flutter/material.dart';

import '../features/tasks/presentation/tasks_screen.dart';
import 'app_theme.dart';

/// Root widget: one screen, the offline task list.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: Brand.appName,
    // Colors, radii, spacing and fonts: lib/app/app_theme.dart.
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    debugShowCheckedModeBanner: false,
    home: const TasksScreen(),
  );
}
