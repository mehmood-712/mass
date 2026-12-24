import 'package:flutter/material.dart';

import '../widgets/common_widgets.dart'; // For reusable widgets
import '../theme/app_theme.dart'; // For consistent styling

class AdminManageAllocationsScreen extends StatelessWidget {
  const AdminManageAllocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Allocations'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Manage Allocations Screen Coming Soon')),
    );
  }
}
