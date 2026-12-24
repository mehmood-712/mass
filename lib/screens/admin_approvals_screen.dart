import 'package:flutter/material.dart';

import '../widgets/common_widgets.dart'; // For reusable widgets
import '../theme/app_theme.dart'; // For consistent styling

class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approvals'),
        backgroundColor: AppTheme.primary,
      ),
      body: Center(child: const Text('Approvals Screen Coming Soon')),
    );
  }
}
