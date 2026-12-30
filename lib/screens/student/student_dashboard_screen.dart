import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/app_drawer.dart';
import '../../widgets/common_widgets.dart';

import '../../data/mock_attendance_data.dart';

import '../../features/auth/auth_provider.dart';
import '../../features/student/student_provider.dart';
import '../../features/attendance/attendance_provider.dart';

import '../../theme/app_theme.dart';

// Student screens
import 'myProfile/student_profile_screen.dart';
import 'myTimetable/student_my_timetable_screen.dart';
import 'submitAttendance/student_selfie_attendance_screen.dart';
import 'mySubjectsAre/student_my_subjects_screen.dart';
import 'myAcademic/student_my_academic_performance_screen.dart';
import 'notifications/student_notifications_screen.dart';

// Existing screens
import '../teacher/attendance_records_screen.dart';
import '../leave_request_screen.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentProvider>().students;
    final attendanceProvider = context.watch<AttendanceProvider>();
    final authProvider = context.watch<AuthProvider>();

    // No student data available.
    if (students.isEmpty) {
      return _buildUnavailableScreen(
        title: 'No Student Information',
        message: 'Student information is currently unavailable.',
        icon: Icons.person_search_outlined,
      );
    }

    // ==========================================================
    // STUDENT IDENTITY MATCHING
    // ==========================================================

    final identity = authProvider.userId?.trim().toLowerCase();
    final userName = authProvider.userName?.trim().toLowerCase();

    MassStudent? matchedStudent;

    for (final currentStudent in students) {
      final studentId = currentStudent.studentId.trim().toLowerCase();

      final rollNumber = currentStudent.rollNumber.trim().toLowerCase();

      final studentName = currentStudent.name.trim().toLowerCase();

      final matchesIdentity =
          identity != null &&
          identity.isNotEmpty &&
          (studentId == identity || rollNumber == identity);

      final matchesName =
          userName != null && userName.isNotEmpty && studentName == userName;

      if (matchesIdentity || matchesName) {
        matchedStudent = currentStudent;
        break;
      }
    }

    // Account not matched.
    if (matchedStudent == null) {
      return _buildUnavailableScreen(
        title: 'Account Not Matched',
        message: 'Student account could not be matched. Please log in again.',
        icon: Icons.person_off_outlined,
      );
    }

    final student = matchedStudent;

    // ==========================================================
    // ATTENDANCE CALCULATIONS
    // ==========================================================

    final records =
        attendanceProvider.getRecordsByStudent(student.studentId).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final presentCount = records
        .where((record) => record.status.toLowerCase() == 'present')
        .length;

    final absentCount = records
        .where((record) => record.status.toLowerCase() == 'absent')
        .length;

    final leaveCount = records
        .where((record) => record.status.toLowerCase() == 'leave')
        .length;

    final totalRecords = presentCount + absentCount + leaveCount;

    final percentage = totalRecords == 0
        ? 0.0
        : (presentCount / totalRecords) * 100;

    // ==========================================================
    // MAIN DASHBOARD
    // ==========================================================

    return Scaffold(
      backgroundColor: AppTheme.background,

      drawer: const AppDrawer(),

      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Student Dashboard',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              _openScreen(context, const StudentNotificationsScreen());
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
              // Welcome
              _buildWelcomeCard(student),

              const SizedBox(height: 24),

              // Attendance heading
              const SectionHeader(
                title: 'My Attendance',
                subtitle: 'Your attendance performance',
              ),

              const SizedBox(height: 14),

              // Attendance percentage
              _buildAttendancePercentage(percentage),

              const SizedBox(height: 16),

              // Attendance summary
              _buildSummaryGrid(
                presentCount: presentCount,
                absentCount: absentCount,
                leaveCount: leaveCount,
              ),

              const SizedBox(height: 24),

              // Quick actions
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Access your student services',
              ),

              const SizedBox(height: 14),

              _buildQuickActions(context, student),

              const SizedBox(height: 24),

              // Recent attendance
              SectionHeader(
                title: 'Recent Attendance',
                subtitle: 'Your latest attendance records',
                trailing: TextButton(
                  onPressed: () {
                    _openScreen(
                      context,
                      AttendanceRecordsScreen(studentId: student.studentId),
                    );
                  },
                  child: const Text('View All'),
                ),
              ),

              const SizedBox(height: 12),

              if (records.isEmpty)
                const EmptyState(
                  title: 'No Attendance Yet',
                  message: 'Your attendance records will appear here.',
                )
              else
                ...records
                    .take(5)
                    .map((record) => _buildAttendanceRecord(record)),

              const SizedBox(height: 24),

              // Student information
              _buildStudentInformation(student),

              const SizedBox(height: 24),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // UNAVAILABLE / ERROR STATE
  // APP DRAWER REMAINS ACCESSIBLE
  // ============================================================

  Widget _buildUnavailableScreen({
    required String title,
    required String message,
    required IconData icon,
  }) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Student Dashboard',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        actions: [const SizedBox(width: 8)],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 55, color: primaryColor),

                const SizedBox(height: 16),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // WELCOME CARD
  // ============================================================

  Widget _buildWelcomeCard(MassStudent student) {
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
            color: primaryColor.withValues(alpha: 0.16),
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
                  student.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 9),

                Text(
                  '${student.className} • Section ${student.section}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),

                const SizedBox(height: 5),

                Text(
                  'Roll No: ${student.rollNumber}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withValues(alpha: 0.15),
            child: Text(
              student.initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ATTENDANCE SUMMARY GRID
  // ============================================================

  Widget _buildSummaryGrid({
    required int presentCount,
    required int absentCount,
    required int leaveCount,
  }) {
    final items = [
      _SummaryItem(
        title: 'Present',
        value: '$presentCount',
        icon: Icons.check_circle_outline_rounded,
        color: AppTheme.present,
      ),
      _SummaryItem(
        title: 'Absent',
        value: '$absentCount',
        icon: Icons.cancel_outlined,
        color: AppTheme.absent,
      ),
      _SummaryItem(
        title: 'Leave',
        value: '$leaveCount',
        icon: Icons.event_busy_outlined,
        color: AppTheme.leave,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;

        final itemWidth = (constraints.maxWidth - (spacing * 2)) / 3;

        return Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              SizedBox(width: itemWidth, child: _buildSummaryCard(items[i])),
              if (i != items.length - 1) const SizedBox(width: spacing),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(_SummaryItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          Icon(item.icon, color: item.color, size: 24),

          const SizedBox(height: 8),

          Text(
            item.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ATTENDANCE PERCENTAGE
  // ============================================================

  Widget _buildAttendancePercentage(double percentage) {
    return Card(
      elevation: 1,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: (percentage / 100).clamp(0.0, 1.0),
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppTheme.divider,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primary,
                    ),
                  ),

                  Center(
                    child: Text(
                      '${percentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 20),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Rate',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  SizedBox(height: 7),

                  Text(
                    'Your attendance performance based on recorded sessions.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // EXACT ORDER: 1 TO 8
  // ============================================================

  Widget _buildQuickActions(BuildContext context, MassStudent student) {
    return Column(
      children: [
        // ------------------------------------------------------
        // ROW 1
        // 1. Submit Attendance
        // 2. My Attendance
        // ------------------------------------------------------

        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'Submit Attendance',
                subtitle: 'Mark your presence',
                icon: Icons.camera_alt_outlined,
                color: AppTheme.primary,
                onTap: () {
                  _openScreen(context, const StudentSelfieAttendanceScreen());
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _actionCard(
                title: 'My Attendance',
                subtitle: 'View attendance history',
                icon: Icons.calendar_month_outlined,
                color: AppTheme.present,
                onTap: () {
                  _openScreen(
                    context,
                    AttendanceRecordsScreen(studentId: student.studentId),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ------------------------------------------------------
        // ROW 2
        // 3. Apply for Leave
        // 4. My Profile
        // ------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'Apply for Leave',
                subtitle: 'Submit a leave request',
                icon: Icons.event_busy_outlined,
                color: AppTheme.leave,
                onTap: () {
                  _openScreen(context, const LeaveRequestScreen());
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _actionCard(
                title: 'My Profile',
                subtitle: 'View personal information',
                icon: Icons.person_outline_rounded,
                color: AppTheme.onDuty,
                onTap: () {
                  _openScreen(context, const StudentProfileScreen());
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ------------------------------------------------------
        // ROW 3
        // 5. My Timetable
        // 6. My Subjects
        // ------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'My Timetable',
                subtitle: 'View your class schedule',
                icon: Icons.calendar_view_week_outlined,
                color: const Color(0xFF356CCB),
                onTap: () {
                  _openScreen(context, const StudentMyTimetableScreen());
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _actionCard(
                title: 'My Subjects',
                subtitle: 'View enrolled subjects',
                icon: Icons.menu_book_outlined,
                color: const Color(0xFF8A5BC2),
                onTap: () {
                  _openScreen(context, const StudentMySubjectsScreen());
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ------------------------------------------------------
        // ROW 4
        // 7. My Academic Performance
        // 8. Notifications
        // ------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'My Academic Performance',
                subtitle: 'View your academic progress',
                icon: Icons.analytics_outlined,
                color: const Color(0xFF24966D),
                onTap: () {
                  _openScreen(
                    context,
                    const StudentMyAcademicPerformanceScreen(),
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _actionCard(
                title: 'Notifications',
                subtitle: 'View updates and alerts',
                icon: Icons.notifications_active_outlined,
                color: const Color(0xFFD18A36),
                onTap: () {
                  _openScreen(context, const StudentNotificationsScreen());
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // ACTION CARD
  // ============================================================

  Widget _actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 135),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 22),
              ),

              const SizedBox(height: 12),

              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppTheme.primary,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECENT ATTENDANCE RECORD
  // ============================================================

  Widget _buildAttendanceRecord(MassAttendanceRecord record) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),

        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withValues(alpha: 0.10),
          child: const Icon(
            Icons.calendar_today_outlined,
            color: AppTheme.primary,
            size: 19,
          ),
        ),

        title: Text(
          _formatDate(record.date),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),

        subtitle: Text(
          record.time.isEmpty ? 'Attendance record' : record.time,
          style: const TextStyle(fontSize: 11),
        ),

        trailing: StatusChip(status: record.status),
      ),
    );
  }

  // ============================================================
  // STUDENT INFORMATION
  // ============================================================

  Widget _buildStudentInformation(MassStudent student) {
    return Card(
      elevation: 1,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Student Information',
              subtitle: 'Your basic academic details',
            ),

            const SizedBox(height: 18),

            _informationRow('Student ID', student.studentId),

            _informationRow('Class', student.className),

            _informationRow('Section', student.section),

            _informationRow('Roll Number', student.rollNumber),
          ],
        ),
      ),
    );
  }

  Widget _informationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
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

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}

// ============================================================
// SUMMARY CARD MODEL
// ============================================================

class _SummaryItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
