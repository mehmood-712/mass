import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart'; // For reusable widgets
import '../../theme/app_theme.dart'; // For consistent styling

class AdminManageStudentsScreen extends StatelessWidget {
  const AdminManageStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Manage Students Screen Coming Soon')),
    );
  }
}
