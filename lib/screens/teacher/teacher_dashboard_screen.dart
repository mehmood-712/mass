import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/app_drawer.dart';
import '../../features/auth/auth_provider.dart';

import 'markAttendance/mark_attendance_screen_1.dart';
import 'markAttendance/mark_attendance_screen_2.dart';
import 'markAttendance/mark_attendance_screen_3.dart';
import 'markAttendance/mark_attendance_screen_4.dart';
import 'markAttendance/mark_attendance_screen_5.dart';
import 'markAttendance/mark_attendance_screen_6.dart';
import 'markAttendance/mark_attendance_screen_7.dart';
import 'manage_students_screen.dart';
import 'attendance_records_screen.dart';
import 'myClasses/teacher_my_classes_screen.dart';
import 'mySubjects/teacher_my_subjects_screen.dart';
import 'viewTimetable/teacher_view_timetable_screen.dart';
import 'applyLeave/teacher_apply_leave_screen.dart';
import 'leaveRequest/teacher_leave_requests_screen.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final String teacherName = authProvider.userName ?? 'Teacher';

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(),

      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Teacher Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(teacherName),

              const SizedBox(height: 24),

              _buildSectionHeading(
                'Today\'s Overview',
                subtitle: 'Your classroom summary',
              ),

              const SizedBox(height: 12),

              _buildOverviewGrid(context),

              const SizedBox(height: 24),

              _buildSectionHeading(
                'Attendance Progress',
                subtitle: 'Today\'s student attendance',
              ),

              const SizedBox(height: 12),

              _buildAttendanceProgress(),

              const SizedBox(height: 24),

              _buildSectionHeading(
                'Quick Actions',
                subtitle: 'Access your teaching tools',
              ),

              const SizedBox(height: 12),

              _buildQuickActions(context),

              const SizedBox(height: 24),

              _buildSectionHeading(
                'Recent Attendance',
                subtitle: 'Latest attendance records',
              ),

              const SizedBox(height: 12),

              _buildRecentAttendance(),

              const SizedBox(height: 20),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // WELCOME SECTION
  // ============================================================

  Widget _buildWelcomeSection(String teacherName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back,',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 7),

                Text(
                  teacherName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Manage your classes and attendance.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          const CircleAvatar(
            radius: 29,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white, size: 34),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION HEADING
  // ============================================================

  Widget _buildSectionHeading(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),

        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ],
    );
  }

  // ============================================================
  // TODAY'S OVERVIEW
  // ============================================================

  Widget _buildOverviewGrid(BuildContext context) {
    final items = [
      const _OverviewItem(
        title: 'Total Students',
        value: '60',
        icon: Icons.people_alt_outlined,
        color: Colors.blue,
      ),
      const _OverviewItem(
        title: 'Present',
        value: '45',
        icon: Icons.check_circle_outline,
        color: Colors.green,
      ),
      const _OverviewItem(
        title: 'Absent',
        value: '10',
        icon: Icons.cancel_outlined,
        color: Colors.red,
      ),
      const _OverviewItem(
        title: 'On Leave',
        value: '5',
        icon: Icons.event_busy_outlined,
        color: Colors.orange,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 650 ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: crossAxisCount == 4 ? 1.35 : 1.65,
          ),
          itemBuilder: (context, index) {
            return _buildOverviewCard(items[index]);
          },
        );
      },
    );
  }

  Widget _buildOverviewCard(_OverviewItem item) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEFF4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(item.icon, color: item.color, size: 25),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ATTENDANCE PROGRESS
  // ============================================================

  Widget _buildAttendanceProgress() {
    const double attendanceProgress = 0.75;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEFF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Attendance',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: primaryColor,
                ),
              ),

              Text(
                '75%',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: attendanceProgress,
              minHeight: 11,
              backgroundColor: Color(0xFFE6EAF0),
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ),

          const SizedBox(height: 10),

          const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 15),

              SizedBox(width: 6),

              Text(
                '45 out of 60 students are present.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS - ALL 8 TEACHER SCREENS
  // ============================================================

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _ActionItem(
        title: 'Take Attendance',
        icon: Icons.fact_check_outlined,
        color: Colors.blue,
        screen: MarkAttendanceScreen(),
      ),

      _ActionItem(
        title: 'Manage Students',
        icon: Icons.people_alt_outlined,
        color: Colors.green,
        screen: ManageStudentsScreen(),
      ),

      _ActionItem(
        title: 'Attendance Records',
        icon: Icons.history,
        color: Colors.orange,
        screen: AttendanceRecordsScreen(),
      ),

      _ActionItem(
        title: 'My Classes',
        icon: Icons.class_outlined,
        color: Colors.purple,
        screen: TeacherMyClassesScreen(),
      ),

      _ActionItem(
        title: 'My Subjects',
        icon: Icons.menu_book_outlined,
        color: Colors.teal,
        screen: TeacherMySubjectsScreen(),
      ),

      _ActionItem(
        title: 'View Timetable',
        icon: Icons.calendar_month_outlined,
        color: Colors.indigo,
        screen: TeacherViewTimetableScreen(),
      ),

      _ActionItem(
        title: 'Apply Leave',
        icon: Icons.note_add_outlined,
        color: Colors.deepOrange,
        screen: TeacherApplyLeaveScreen(),
      ),

      _ActionItem(
        title: 'Leave Requests',
        icon: Icons.pending_actions_outlined,
        color: Colors.brown,
        screen: TeacherLeaveRequestsScreen(),
      ),
    ];

    // Is function ke baqi existing code ko unchanged rakho.

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 650 ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: crossAxisCount == 4 ? 1.65 : 2.2,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];

            return _buildActionCard(context, action);
          },
        );
      },
    );
  }

  Widget _buildActionCard(BuildContext context, _ActionItem action) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => action.screen),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFECEFF4)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: action.color.withValues(alpha: 0.12),
                child: Icon(action.icon, color: action.color, size: 21),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  action.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 11,
                color: Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECENT ATTENDANCE
  // ============================================================

  Widget _buildRecentAttendance() {
    final records = [
      const _RecentAttendanceItem(
        studentName: 'Hamza Yousaf',
        studentId: 'MASS-01-01-2025-001',
        status: 'Present',
        date: 'Today',
      ),

      const _RecentAttendanceItem(
        studentName: 'Aiman Siddiqui',
        studentId: 'MASS-01-01-2025-002',
        status: 'Absent',
        date: 'Today',
      ),

      const _RecentAttendanceItem(
        studentName: 'Abdullah Qureshi',
        studentId: 'MASS-01-01-2025-003',
        status: 'Present',
        date: 'Today',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEFF4)),
      ),
      child: Column(
        children: List.generate(records.length, (index) {
          final record = records[index];

          return Column(
            children: [
              _buildAttendanceTile(record),

              if (index != records.length - 1)
                const Divider(
                  height: 1,
                  indent: 65,
                  endIndent: 12,
                  color: Color(0xFFECEFF4),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAttendanceTile(_RecentAttendanceItem record) {
    final bool isPresent = record.status == 'Present';

    final Color statusColor = isPresent ? Colors.green : Colors.red;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),

      leading: CircleAvatar(
        backgroundColor: primaryColor.withValues(alpha: 0.08),
        child: const Icon(Icons.person_outline, color: primaryColor),
      ),

      title: Text(
        record.studentName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),

      subtitle: Text(
        '${record.studentId} • ${record.date}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 10, color: Colors.black54),
      ),

      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          record.status,
          style: TextStyle(
            color: statusColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Center(
      child: Text(
        'MASS • Student Attendance Management System',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
      ),
    );
  }
}

// ============================================================
// QUICK ACTION MODEL
// ============================================================

class _ActionItem {
  final String title;
  final IconData icon;
  final Color color;
  final Widget screen;

  const _ActionItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.screen,
  });
}

// ============================================================
// OVERVIEW MODEL
// ============================================================

class _OverviewItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _OverviewItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

// ============================================================
// RECENT ATTENDANCE MODEL
// ============================================================

class _RecentAttendanceItem {
  final String studentName;
  final String studentId;
  final String status;
  final String date;

  const _RecentAttendanceItem({
    required this.studentName,
    required this.studentId,
    required this.status,
    required this.date,
  });
}
