import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/home/home_shell.dart';

class SagiCheckApp extends StatelessWidget {
  const SagiCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '사기체크',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
