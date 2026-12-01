import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'attendance_records_screen.dart';
import 'leave_request_screen.dart';
import 'login_screen.dart';
import 'mark_attendance_screen.dart';
import 'student_dashboard_screen.dart';
import 'teacher_dashboard_screen.dart';

class DemoMenuScreen extends StatelessWidget {
  const DemoMenuScreen({super.key});

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'MASS UI Demo Mehmood wala',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 28),

              _buildSectionTitle('Authentication'),
              const SizedBox(height: 12),
              _buildMenuCard(
                context,
                title: 'Login Screen',
                subtitle: 'Teacher and student login interface',
                icon: Icons.login_rounded,
                onTap: () => _openScreen(context, const LoginScreen()),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle('Teacher Screens'),
              const SizedBox(height: 12),
              _buildMenuCard(
                context,
                title: 'Teacher Dashboard',
                subtitle: 'Overview, attendance and quick actions',
                icon: Icons.dashboard_rounded,
                onTap: () =>
                    _openScreen(context, const TeacherDashboardScreen()),
              ),
              _buildMenuCard(
                context,
                title: 'Mark Attendance',
                subtitle: 'Select class and mark student attendance',
                icon: Icons.fact_check_rounded,
                onTap: () => _openScreen(context, const MarkAttendanceScreen()),
              ),
              _buildMenuCard(
                context,
                title: 'Attendance Records',
                subtitle: 'Search and filter attendance history',
                icon: Icons.receipt_long_rounded,
                onTap: () =>
                    _openScreen(context, const AttendanceRecordsScreen()),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle('Student Screens'),
              const SizedBox(height: 12),
              _buildMenuCard(
                context,
                title: 'Student Dashboard',
                subtitle: 'Attendance percentage and student overview',
                icon: Icons.school_rounded,
                onTap: () =>
                    _openScreen(context, const StudentDashboardScreen()),
              ),
              _buildMenuCard(
                context,
                title: 'Leave Request',
                subtitle: 'Apply for leave and view request history',
                icon: Icons.event_note_rounded,
                onTap: () => _openScreen(context, const LeaveRequestScreen()),
              ),

              const SizedBox(height: 20),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.school_rounded, color: Colors.white, size: 34),
          SizedBox(height: 16),
          Text(
            'MASS Attendance System',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'UI Theme Demonstration',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'MASS UI Demo • Version 1.0',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ),
    );
  }
}
