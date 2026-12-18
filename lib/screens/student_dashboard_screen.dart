import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'student_profile_screen.dart';
import '../widgets/app_drawer.dart';
import '../data/mock_attendance_data.dart';
import '../features/auth/auth_provider.dart';
import '../features/student/student_provider.dart';
import '../features/attendance/attendance_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'attendance_records_screen.dart';
import 'leave_request_screen.dart';
import 'student_selfie_attendance_screen.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature screen will be connected soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentProvider>().students;
    final attendanceProvider = context.watch<AttendanceProvider>();
    final authProvider = context.watch<AuthProvider>();

    if (students.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text('Student Dashboard')),
        body: const Center(child: Text('No student information available.')),
      );
    }

    // Student identity from AuthProvider.
    final identity = authProvider.userId?.trim().toLowerCase();
    final userName = authProvider.userName?.trim().toLowerCase();

    MassStudent? matchedStudent;

    // Match using Student ID, Roll Number, or Student Name.
    for (final currentStudent in students) {
      final studentId = currentStudent.studentId.trim().toLowerCase();
      final rollNumber = currentStudent.rollNumber.trim().toLowerCase();
      final studentName = currentStudent.name.trim().toLowerCase();

      if ((identity != null &&
              identity.isNotEmpty &&
              (studentId == identity || rollNumber == identity)) ||
          (userName != null &&
              userName.isNotEmpty &&
              studentName == userName)) {
        matchedStudent = currentStudent;
        break;
      }
    }

    if (matchedStudent == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text('Student Dashboard')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Student account could not be matched. Please log in again.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final student = matchedStudent;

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

    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications.')),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(student),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'My Attendance',
                subtitle: 'Your attendance performance',
              ),
              const SizedBox(height: 14),
              _buildAttendancePercentage(percentage),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Present',
                      value: '$presentCount',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppTheme.present,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      title: 'Absent',
                      value: '$absentCount',
                      icon: Icons.cancel_outlined,
                      color: AppTheme.absent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      title: 'Leave',
                      value: '$leaveCount',
                      icon: Icons.event_busy_outlined,
                      color: AppTheme.leave,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Manage your attendance activities',
              ),
              const SizedBox(height: 14),
              _buildQuickActions(context, student),
              const SizedBox(height: 24),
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
              _buildStudentInformation(student),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(MassStudent student) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF002366), Color(0xFF0A1D56)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  student.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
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

  Widget _buildAttendancePercentage(double percentage) {
    return Card(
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

  Widget _buildQuickActions(BuildContext context, MassStudent student) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'Submit Attendance',
                subtitle: 'Mark your presence',
                icon: Icons.camera_alt_outlined,
                color: AppTheme.primary,
                onTap: () =>
                    _openScreen(context, const StudentSelfieAttendanceScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _actionCard(
                title: 'My Attendance',
                subtitle: 'View attendance history',
                icon: Icons.calendar_month_outlined,
                color: AppTheme.present,
                onTap: () => _openScreen(
                  context,
                  AttendanceRecordsScreen(studentId: student.studentId),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _actionCard(
                title: 'Apply for Leave',
                subtitle: 'Submit a leave request',
                icon: Icons.event_busy_outlined,
                color: AppTheme.leave,
                onTap: () => _openScreen(context, const LeaveRequestScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _actionCard(
                title: 'My Profile',
                subtitle: 'View personal information',
                icon: Icons.person_outline_rounded,
                color: AppTheme.onDuty,
                onTap: () => _openScreen(context, const StudentProfileScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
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

  Widget _buildAttendanceRecord(MassAttendanceRecord record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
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
        subtitle: Text(record.time.isEmpty ? 'Attendance record' : record.time),
        trailing: StatusChip(status: record.status),
      ),
    );
  }

  Widget _buildStudentInformation(MassStudent student) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Student Information',
              subtitle: 'Your basic academic details',
            ),
            const SizedBox(height: 16),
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
      padding: const EdgeInsets.only(bottom: 12),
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
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}

// todo: My Profile screen is not implemented yet. It will be connected in future updates.
