import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart'; // For reusable widgets
import '../../theme/app_theme.dart'; // For consistent styling

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Profile'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Admin Profile Screen Coming Soon')),
    );
  }
}
