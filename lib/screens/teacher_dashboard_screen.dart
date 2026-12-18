import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/app_drawer.dart';
import '../data/mock_attendance_data.dart';
import '../features/auth/auth_provider.dart';
import '../features/student/student_provider.dart';
import '../features/attendance/attendance_provider.dart';
import '../features/attendance/leave_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'mark_attendance_screen.dart';
import 'attendance_records_screen.dart';
import 'manage_students_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final GlobalKey _leaveRequestsKey = GlobalKey();

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _scrollToLeaveRequests() {
    final targetContext = _leaveRequestsKey.currentContext;

    if (targetContext == null) return;

    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _updateAttendanceForLeave(
    BuildContext context,
    MassLeaveRequest request,
    String status,
  ) {
    final students = context.read<StudentProvider>().students;

    MassStudent? matchedStudent;

    for (final student in students) {
      if (student.rollNumber == request.rollNumber) {
        matchedStudent = student;
        break;
      }
    }

    if (matchedStudent == null) return;

    final attendanceProvider = context.read<AttendanceProvider>();

    final studentRecords = attendanceProvider.getRecordsByStudent(
      matchedStudent.studentId,
    );

    MassAttendanceRecord? existingRecord;

    for (final record in studentRecords) {
      if (record.date.year == request.leaveDate.year &&
          record.date.month == request.leaveDate.month &&
          record.date.day == request.leaveDate.day) {
        existingRecord = record;
        break;
      }
    }

    if (existingRecord != null) {
      attendanceProvider.updateAttendanceStatus(
        studentId: matchedStudent.studentId,
        date: request.leaveDate,
        newStatus: status,
        newTime: existingRecord.time,
      );
    } else {
      attendanceProvider.addAttendanceRecord(
        MassAttendanceRecord(
          studentId: matchedStudent.studentId,
          studentName: matchedStudent.name,
          rollNumber: matchedStudent.rollNumber,
          className: matchedStudent.className,
          date: request.leaveDate,
          status: status,
          time: '--',
        ),
      );
    }
  }

  void _approveLeave(BuildContext context, MassLeaveRequest request) {
    _updateAttendanceForLeave(context, request, 'Leave');

    context.read<LeaveProvider>().approveLeave(
      rollNumber: request.rollNumber,
      leaveDate: request.leaveDate,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${request.studentName} leave approved.'),
        backgroundColor: AppTheme.present,
      ),
    );
  }

  void _rejectLeave(BuildContext context, MassLeaveRequest request) {
    _updateAttendanceForLeave(context, request, 'Absent');

    context.read<LeaveProvider>().rejectLeave(
      rollNumber: request.rollNumber,
      leaveDate: request.leaveDate,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${request.studentName} leave rejected.'),
        backgroundColor: AppTheme.absent,
      ),
    );
  }

  void _approveAllLeaves(
    BuildContext context,
    List<MassLeaveRequest> pendingRequests,
  ) {
    if (pendingRequests.isEmpty) return;

    for (final request in pendingRequests) {
      _updateAttendanceForLeave(context, request, 'Leave');
    }

    context.read<LeaveProvider>().approveAllPending();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${pendingRequests.length} leave request(s) approved.'),
        backgroundColor: AppTheme.present,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentProvider>().students;
    final attendanceProvider = context.watch<AttendanceProvider>();
    final leaveProvider = context.watch<LeaveProvider>();

    final teacherName = context.watch<AuthProvider>().userName ?? 'Teacher';

    debugPrint('DASHBOARD USER NAME: $teacherName');

    final attendanceRecords = attendanceProvider.attendanceRecords;
    final pendingLeaveRequests = leaveProvider.pendingLeaveRequests;

    final presentCount = attendanceProvider.getCountByStatus('Present');
    final absentCount = attendanceProvider.getCountByStatus('Absent');
    final leaveCount = attendanceProvider.getCountByStatus('Leave');

    final totalAttendance = presentCount + absentCount + leaveCount;

    final attendancePercentage = totalAttendance == 0
        ? 0.0
        : (presentCount / totalAttendance) * 100;

    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: const AppDrawer(),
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
              _buildWelcomeSection(context, teacherName),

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
                    value: '$presentCount',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppTheme.present,
                    subtitle: 'Students present',
                  ),
                  SummaryCard(
                    title: 'Absent',
                    value: '$absentCount',
                    icon: Icons.cancel_outlined,
                    color: AppTheme.absent,
                    subtitle: 'Students absent',
                  ),
                  SummaryCard(
                    title: 'On Leave',
                    value: '$leaveCount',
                    icon: Icons.event_busy_outlined,
                    color: AppTheme.leave,
                    subtitle: 'Approved leave',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildAttendanceProgress(context, attendancePercentage),

              const SizedBox(height: 24),

              SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Frequently used teacher activities',
                trailing: TextButton(
                  onPressed: _scrollToLeaveRequests,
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
                    _openScreen(context, const AttendanceRecordsScreen());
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

              KeyedSubtree(
                key: _leaveRequestsKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Pending Leave Requests',
                      subtitle: 'Leave applications awaiting review',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusChip(
                            status: '${pendingLeaveRequests.length} Pending',
                          ),
                          if (pendingLeaveRequests.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            TextButton(
                              onPressed: () {
                                _approveAllLeaves(
                                  context,
                                  pendingLeaveRequests,
                                );
                              },
                              child: const Text('Approve All'),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (pendingLeaveRequests.isEmpty)
                      const EmptyState(
                        title: 'All Caught Up',
                        message: 'There are no pending leave requests.',
                        icon: Icons.task_alt_rounded,
                      )
                    else
                      ...pendingLeaveRequests.map(
                        (request) => _buildLeaveTile(context, request),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context, String teacherName) {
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
                  teacherName,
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

  Widget _buildAttendanceProgress(BuildContext context, double percentage) {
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
          title: 'Take Attendance',
          icon: Icons.fact_check_outlined,
          color: AppTheme.primary,
          onTap: () {
            _openScreen(context, const MarkAttendanceScreen());
          },
        ),
        _quickAction(
          title: 'Manage Students',
          icon: Icons.groups_outlined,
          color: AppTheme.onDuty,
          onTap: () {
            _openScreen(context, const ManageStudentsScreen());
          },
        ),
        _quickAction(
          title: 'Attendance Records',
          icon: Icons.calendar_month_outlined,
          color: AppTheme.present,
          onTap: () {
            _openScreen(context, const AttendanceRecordsScreen());
          },
        ),
        _quickAction(
          title: 'Leave Requests',
          icon: Icons.event_note_outlined,
          color: AppTheme.leave,
          onTap: _scrollToLeaveRequests,
        ),
      ],
    );
  }

  Widget _quickAction({
    required String title,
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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.leaveLight,
                  child: const Icon(
                    Icons.event_busy_outlined,
                    color: AppTheme.leave,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.studentName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${request.className} • Roll ${request.rollNumber}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: 'Pending'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${request.reason} • ${_formatDate(request.leaveDate)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _rejectLeave(context, request);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.absent,
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _approveLeave(context, request);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.present,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}

// todo: Manage Students screen is not implemented yet. It will be connected in future updates.
