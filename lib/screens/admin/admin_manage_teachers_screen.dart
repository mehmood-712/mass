import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart'; // For reusable widgets
import '../../theme/app_theme.dart'; // For consistent styling

class AdminManageTeachersScreen extends StatelessWidget {
  const AdminManageTeachersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Teachers'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Manage Teachers Screen Coming Soon')),
    );
  }
}
