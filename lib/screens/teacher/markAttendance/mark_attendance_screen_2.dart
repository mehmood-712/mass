// TEACHER ATTENDANCE: Check-in, Check-out & History

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class MyAttendanceTab extends StatefulWidget {
  const MyAttendanceTab({super.key});

  @override
  State<MyAttendanceTab> createState() => _MyAttendanceTabState();
}

class _MyAttendanceTabState extends State<MyAttendanceTab> {
  DateTime? _teacherAttendanceDate;
  DateTime? _teacherCheckInTime;
  DateTime? _teacherCheckOutTime;

  final List<_TeacherAttendanceHistory> _teacherAttendanceHistory = [];

  bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '--';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    return '${hours}h ${minutes}m';
  }

  void _prepareTeacherSessionForToday() {
    final today = DateTime.now();

    if (_teacherAttendanceDate == null ||
        !_isSameDate(_teacherAttendanceDate!, today)) {
      _teacherAttendanceDate = DateTime(today.year, today.month, today.day);

      _teacherCheckInTime = null;
      _teacherCheckOutTime = null;
    }
  }

  String get _teacherAttendanceStatus {
    if (_teacherCheckInTime == null) {
      return 'Not Checked In';
    }

    if (_teacherCheckOutTime == null) {
      return 'Checked In';
    }

    return 'Completed';
  }

  Duration get _teacherWorkingDuration {
    if (_teacherCheckInTime == null) {
      return Duration.zero;
    }

    final endTime = _teacherCheckOutTime ?? DateTime.now();

    return endTime.difference(_teacherCheckInTime!);
  }

  void _teacherCheckIn() {
    _prepareTeacherSessionForToday();

    if (_teacherCheckInTime != null) {
      _showMessage('You have already checked in today.');
      return;
    }

    setState(() {
      _teacherCheckInTime = DateTime.now();
    });

    _showMessage('Teacher check-in recorded successfully.');
  }

  void _teacherCheckOut() {
    _prepareTeacherSessionForToday();

    if (_teacherCheckInTime == null) {
      _showMessage('Please check in before checking out.');
      return;
    }

    if (_teacherCheckOutTime != null) {
      _showMessage('You have already checked out today.');
      return;
    }

    final checkOutTime = DateTime.now();

    if (checkOutTime.isBefore(_teacherCheckInTime!)) {
      _showMessage('Check-out time cannot be before check-in.');
      return;
    }

    setState(() {
      _teacherCheckOutTime = checkOutTime;

      _teacherAttendanceHistory.insert(
        0,
        _TeacherAttendanceHistory(
          date: _teacherAttendanceDate!,
          checkIn: _teacherCheckInTime!,
          checkOut: _teacherCheckOutTime!,
        ),
      );
    });

    _showMessage('Teacher check-out recorded successfully.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCheckedIn = _teacherCheckInTime != null;
    final isCheckedOut = _teacherCheckOutTime != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'My Attendance',
              subtitle: 'Manage your daily check-in and check-out',
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "Today's Attendance",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        StatusChip(status: _teacherAttendanceStatus),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _formatDate(DateTime.now()),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _teacherTimingCard(
                            title: 'Check In',
                            time: _formatTime(_teacherCheckInTime),
                            icon: Icons.login_rounded,
                            color: AppTheme.present,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _teacherTimingCard(
                            title: 'Check Out',
                            time: _formatTime(_teacherCheckOutTime),
                            icon: Icons.logout_rounded,
                            color: AppTheme.absent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Working Duration',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            _formatDuration(_teacherWorkingDuration),
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isCheckedIn ? null : _teacherCheckIn,
                            icon: const Icon(Icons.login_rounded),
                            label: const Text('Check In'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.present,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: !isCheckedIn || isCheckedOut
                                ? null
                                : _teacherCheckOut,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Check Out'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.absent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Attendance History',
              subtitle: 'Your completed daily attendance records',
            ),
            const SizedBox(height: 12),
            if (_teacherAttendanceHistory.isEmpty)
              const EmptyState(
                title: 'No Attendance History',
                message: 'Your completed attendance records will appear here.',
                icon: Icons.history_rounded,
              )
            else
              ..._teacherAttendanceHistory.map(_buildTeacherHistoryCard),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppTheme.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This teacher attendance screen currently uses '
                      'local demo data. Attendance is not yet saved '
                      'to Supabase or the AttendanceProvider.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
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

  Widget _teacherTimingCard({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            time,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherHistoryCard(_TeacherAttendanceHistory record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDate(record.date),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const StatusChip(status: 'Completed'),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _historyTimeColumn(
                    title: 'Check In',
                    time: _formatTime(record.checkIn),
                    icon: Icons.login_rounded,
                    color: AppTheme.present,
                  ),
                ),
                Expanded(
                  child: _historyTimeColumn(
                    title: 'Check Out',
                    time: _formatTime(record.checkOut),
                    icon: Icons.logout_rounded,
                    color: AppTheme.absent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Duration: ${_formatDuration(record.checkOut.difference(record.checkIn))}',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyTimeColumn({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TeacherAttendanceHistory {
  final DateTime date;
  final DateTime checkIn;
  final DateTime checkOut;

  const _TeacherAttendanceHistory({
    required this.date,
    required this.checkIn,
    required this.checkOut,
  });
}

// Next file connection: File 1 ka MyAttendanceTab import is file ko main screen ke My Attendance tab mein display karta hai.
