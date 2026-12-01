import 'package:flutter/material.dart';

import '../data/mock_attendance_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final students = MockAttendanceData.students;
    final attendanceRecords = MockAttendanceData.attendanceRecords;
    final leaveRequests = MockAttendanceData.leaveRequests;

    final pendingLeaves = leaveRequests
        .where((request) => request.status.toLowerCase() == 'pending')
        .length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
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
              _buildWelcomeSection(context),

              const SizedBox(height: 24),

              const SectionHeader(
                title: "Today's Overview",
                subtitle: 'Attendance summary for your school',
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  SummaryCard(
                    title: 'Total Students',
                    value: '${students.length}',
                    icon: Icons.groups_rounded,
                    color: AppTheme.primary,
                    subtitle: 'Registered students',
                  ),
                  SummaryCard(
                    title: 'Present',
                    value: '${MockAttendanceData.totalPresent}',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppTheme.present,
                    subtitle: 'Students present',
                  ),
                  SummaryCard(
                    title: 'Absent',
                    value: '${MockAttendanceData.totalAbsent}',
                    icon: Icons.cancel_outlined,
                    color: AppTheme.absent,
                    subtitle: 'Students absent',
                  ),
                  SummaryCard(
                    title: 'On Leave',
                    value: '${MockAttendanceData.totalLeave}',
                    icon: Icons.event_busy_outlined,
                    color: AppTheme.leave,
                    subtitle: 'Approved leave',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildAttendanceProgress(context),

              const SizedBox(height: 24),

              SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Frequently used teacher activities',
                trailing: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('More actions will be available soon.'),
                      ),
                    );
                  },
                  child: const Text('More'),
                ),
              ),

              const SizedBox(height: 14),

              _buildQuickActions(context),

              const SizedBox(height: 24),

              SectionHeader(
                title: 'Recent Attendance',
                subtitle: 'Latest attendance records',
                trailing: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Attendance records screen is coming soon.',
                        ),
                      ),
                    );
                  },
                  child: const Text('View All'),
                ),
              ),

              const SizedBox(height: 12),

              if (attendanceRecords.isEmpty)
                const EmptyState(
                  title: 'No Attendance Records',
                  message: 'Attendance records will appear here.',
                )
              else
                ...attendanceRecords
                    .take(4)
                    .map((record) => _buildAttendanceTile(context, record)),

              const SizedBox(height: 24),

              SectionHeader(
                title: 'Pending Leave Requests',
                subtitle: 'Leave applications awaiting review',
                trailing: StatusChip(status: '$pendingLeaves Pending'),
              ),

              const SizedBox(height: 12),

              if (pendingLeaves == 0)
                const EmptyState(
                  title: 'All Caught Up',
                  message: 'There are no pending leave requests.',
                  icon: Icons.task_alt_rounded,
                )
              else
                ...leaveRequests
                    .where(
                      (request) => request.status.toLowerCase() == 'pending',
                    )
                    .map((request) => _buildLeaveTile(context, request)),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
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
                  MockAttendanceData.teacherName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  MockAttendanceData.schoolName,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceProgress(BuildContext context) {
    final percentage = MockAttendanceData.attendancePercentage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overall Attendance',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attendance percentage',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (percentage / 100).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: AppTheme.divider,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        _quickAction(
          context,
          title: 'Take Attendance',
          icon: Icons.fact_check_outlined,
          color: AppTheme.primary,
        ),
        _quickAction(
          context,
          title: 'Manage Students',
          icon: Icons.groups_outlined,
          color: AppTheme.onDuty,
        ),
        _quickAction(
          context,
          title: 'Attendance Records',
          icon: Icons.calendar_month_outlined,
          color: AppTheme.present,
        ),
        _quickAction(
          context,
          title: 'Leave Requests',
          icon: Icons.event_note_outlined,
          color: AppTheme.leave,
        ),
      ],
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title screen will be connected soon.')),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceTile(
    BuildContext context,
    MassAttendanceRecord record,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
          child: Text(
            record.studentName.isNotEmpty
                ? record.studentName[0].toUpperCase()
                : '?',
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          record.studentName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${record.className} • Roll ${record.rollNumber}'),
        trailing: StatusChip(status: record.status),
      ),
    );
  }

  Widget _buildLeaveTile(BuildContext context, MassLeaveRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: AppTheme.leaveLight,
          child: const Icon(Icons.event_busy_outlined, color: AppTheme.leave),
        ),
        title: Text(
          request.studentName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${request.className} • ${request.reason}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const StatusChip(status: 'Pending'),
      ),
    );
  }
}
