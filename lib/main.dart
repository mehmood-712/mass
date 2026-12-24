import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/auth_provider.dart';
import 'features/student/student_provider.dart';
import 'features/attendance/attendance_provider.dart';
import 'features/attendance/leave_provider.dart';
import 'screens/demo_menu_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Supabase initialization with error handling
    await Supabase.initialize(
      url: 'https://axcbkxmkbzeeppsafclo.supabase.co',
      anonKey: 'sb_publishable_cD0kFBjzSlcXutbdfYzkUQ_QfDk0AcI',
    );
  } catch (e) {
    debugPrint('Error initializing Supabase: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
      ],
      child: const MassDemoApp(),
    ),
  );
}

class MassDemoApp extends StatelessWidget {
  const MassDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MASS Attendance System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DemoMenuScreen(), // Keep DemoMenuScreen as the initial screen
    );
  }
}
