import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/auth_provider.dart';
import '../theme/app_theme.dart';

import '../screens/demo_menu_screen.dart';
import '../screens/login_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(authProvider),

          const Divider(),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.home_rounded,
                  title: 'Welcome Screen',
                  screen: const DemoMenuScreen(),
                ),

                _buildMenuItem(
                  context,
                  icon: Icons.login_rounded,
                  title: 'Login',
                  screen: LoginScreen(role: authProvider.userRole ?? 'Teacher'),
                ),
              ],
            ),
          ),

          const Divider(),

          _buildLogoutItem(context, authProvider),
        ],
      ),
    );
  }

  Widget _buildHeader(AuthProvider authProvider) {
    return UserAccountsDrawerHeader(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.imperialBlue, AppTheme.midnightRoyalBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      accountName: Text(
        authProvider.userName ?? 'Guest',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      accountEmail: Text(
        authProvider.userRole ?? 'Role not assigned',
        style: const TextStyle(color: Colors.white70),
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        child: Text(
          authProvider.userName != null && authProvider.userName!.isNotEmpty
              ? authProvider.userName![0].toUpperCase()
              : '?',
          style: const TextStyle(
            color: AppTheme.imperialBlue,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget screen,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textPrimary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      onTap: () {
        Navigator.pop(context);

        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
    );
  }

  Widget _buildLogoutItem(BuildContext context, AuthProvider authProvider) {
    return ListTile(
      leading: const Icon(Icons.logout_rounded, color: AppTheme.textPrimary),
      title: const Text(
        'Logout',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      onTap: () async {
        final currentRole = authProvider.userRole;

        if (currentRole == null || currentRole.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to identify logged-in user role.'),
            ),
          );
          return;
        }

        try {
          await Supabase.instance.client.auth.signOut();

          if (!context.mounted) return;

          authProvider.logout();

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => LoginScreen(role: currentRole)),
            (route) => false,
          );
        } catch (error) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Logout failed: $error')));
        }
      },
    );
  }
}
