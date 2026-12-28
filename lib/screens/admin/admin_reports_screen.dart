import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart'; // For reusable widgets
import '../../theme/app_theme.dart'; // For consistent styling

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Reports Screen Coming Soon')),
    );
  }
}
