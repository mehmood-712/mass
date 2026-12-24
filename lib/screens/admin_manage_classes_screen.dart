import 'package:flutter/material.dart';

import '../widgets/common_widgets.dart'; // For reusable widgets
import '../theme/app_theme.dart'; // For consistent styling

class AdminManageClassesScreen extends StatelessWidget {
  const AdminManageClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Classes'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Manage Classes Screen Coming Soon')),
    );
  }
}
