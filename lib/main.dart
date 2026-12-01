import 'package:flutter/material.dart';

import 'screens/demo_menu_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MassDemoApp());
}

class MassDemoApp extends StatelessWidget {
  const MassDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MASS Attendance System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DemoMenuScreen(),
    );
  }
}
