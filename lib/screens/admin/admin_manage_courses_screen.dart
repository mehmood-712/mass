import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart'; // For reusable widgets
import '../../theme/app_theme.dart'; // For consistent styling

class AdminManageCoursesScreen extends StatelessWidget {
  const AdminManageCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Courses'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Manage Courses Screen Coming Soon')),
    );
  }
}
