import 'package:flutter/material.dart';
import 'app_entry_screen.dart';
import 'ui/theme/app_theme.dart';

void main() {
  runApp(const A7sablyApp());
}

/// Main application widget for A7sably - Dynamic Calculation Engine
class A7sablyApp extends StatelessWidget {
  const A7sablyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'A7sably - Calculator Library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AppEntryScreen(),
    );
  }
}
