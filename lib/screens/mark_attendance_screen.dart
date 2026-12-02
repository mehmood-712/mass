import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_attendance_data.dart';
import '../features/student/student_provider.dart';
import '../features/attendance/attendance_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  late MassClass _selectedClass;

  final Map<String, String> _attendance = {};

  bool _isConfirmed = false;

  @override
  void initState() {
    super.initState();

    final classes = context.read<StudentProvider>().classes;

    if (classes.isNotEmpty) {
      _selectedClass = classes.first;
    }

    for (final student in context.read<StudentProvider>().students) {
      _attendance[student.studentId] = 'Present';
    }
  }

  List<MassStudent> get _classStudents {
    final studentProvider = context.read<StudentProvider>();

    return studentProvider.students.where((student) {
      return student.className == _selectedClass.name &&
          student.section == _selectedClass.section;
    }).toList();
  }

  int get _presentCount {
    return _classStudents
        .where((student) => _attendance[student.studentId] == 'Present')
        .length;
  }

  int get _absentCount {
    return _classStudents
        .where((student) => _attendance[student.studentId] == 'Absent')
        .length;
  }

  int get _leaveCount {
    return _classStudents
        .where((student) => _attendance[student.studentId] == 'Leave')
        .length;
  }

  void _updateStatus(String studentId, String status) {
    if (_isConfirmed) return;

    setState(() {
      _attendance[studentId] = status;
    });
  }

  void _confirmAttendance() {
    final students = _classStudents;

    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students found in this class.')),
      );
      return;
    }

    final attendanceProvider = context.read<AttendanceProvider>();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final time =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';

    for (final student in students) {
      final status = _attendance[student.studentId] ?? 'Present';

      final existingRecords = attendanceProvider
          .getRecordsByStudent(student.studentId)
          .where((record) {
            return record.date.year == today.year &&
                record.date.month == today.month &&
                record.date.day == today.day;
          })
          .toList();

      if (existingRecords.isNotEmpty) {
        attendanceProvider.updateAttendanceStatus(
          studentId: student.studentId,
          date: today,
          newStatus: status,
          newTime: time,
        );
      } else {
        attendanceProvider.addAttendanceRecord(
          MassAttendanceRecord(
            studentId: student.studentId,
            studentName: student.name,
            rollNumber: student.rollNumber,
            className: student.className,
            date: today,
            status: status,
            time: time,
          ),
        );
      }
    }

    setState(() {
      _isConfirmed = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attendance confirmed and saved successfully.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changeClass(MassClass? newClass) {
    if (newClass == null || _isConfirmed) return;

    setState(() {
      _selectedClass = newClass;
    });
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final classes = studentProvider.classes;

    final students = studentProvider.students.where((student) {
      return student.className == _selectedClass.name &&
          student.section == _selectedClass.section;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Attendance help is not available yet.'),
                ),
              );
            },
            icon: const Icon(Icons.help_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Class Attendance',
                      subtitle: 'Review and mark student attendance',
                    ),
                    const SizedBox(height: 20),
                    _buildDateCard(),
                    const SizedBox(height: 20),
                    _buildClassSelector(classes),
                    const SizedBox(height: 20),
                    const SectionHeader(
                      title: 'Attendance Summary',
                      subtitle: 'Current class status',
                    ),
                    const SizedBox(height: 12),
                    _buildSummary(),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Student List',
                      subtitle: '${students.length} students in selected class',
                      trailing: StatusChip(
                        status: _isConfirmed ? 'Confirmed' : 'Pending',
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (students.isEmpty)
                      const EmptyState(
                        title: 'No Students Found',
                        message: 'There are no students in this class yet.',
                        icon: Icons.groups_outlined,
                      )
                    else
                      ...students.map((student) => _buildStudentCard(student)),
                    const SizedBox(height: 16),
                    if (_isConfirmed)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.presentLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              color: AppTheme.present,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Attendance has been confirmed and saved.',
                                style: TextStyle(
                                  color: AppTheme.present,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _buildBottomAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    final now = DateTime.now();

    final date =
        '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Attendance Date',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${weekdays[now.weekday - 1]}, $date',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const StatusChip(status: 'Today'),
          ],
        ),
      ),
    );
  }

  Widget _buildClassSelector(List<MassClass> classes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Class',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<MassClass>(
          initialValue: _selectedClass,
          isExpanded: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.class_outlined),
            hintText: 'Choose a class',
          ),
          items: classes.map((massClass) {
            return DropdownMenuItem<MassClass>(
              value: massClass,
              child: Text('${massClass.name} - Section ${massClass.section}'),
            );
          }).toList(),
          onChanged: _isConfirmed ? null : _changeClass,
        ),
      ],
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryItem(
            title: 'Present',
            count: _presentCount,
            color: AppTheme.present,
            background: AppTheme.presentLight,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryItem(
            title: 'Absent',
            count: _absentCount,
            color: AppTheme.absent,
            background: AppTheme.absentLight,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryItem(
            title: 'Leave',
            count: _leaveCount,
            color: AppTheme.leave,
            background: AppTheme.leaveLight,
          ),
        ),
      ],
    );
  }

  Widget _summaryItem({
    required String title,
    required int count,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(MassStudent student) {
    final status = _attendance[student.studentId] ?? 'Present';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: Text(
                    student.initials,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Roll No: ${student.rollNumber}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statusButton(
                    label: 'Present',
                    status: 'Present',
                    selectedStatus: status,
                    color: AppTheme.present,
                    background: AppTheme.presentLight,
                    studentId: student.studentId,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _statusButton(
                    label: 'Absent',
                    status: 'Absent',
                    selectedStatus: status,
                    color: AppTheme.absent,
                    background: AppTheme.absentLight,
                    studentId: student.studentId,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _statusButton(
                    label: 'Leave',
                    status: 'Leave',
                    selectedStatus: status,
                    color: AppTheme.leave,
                    background: AppTheme.leaveLight,
                    studentId: student.studentId,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusButton({
    required String label,
    required String status,
    required String selectedStatus,
    required Color color,
    required Color background,
    required String studentId,
  }) {
    final isSelected = selectedStatus == status;

    return InkWell(
      onTap: _isConfirmed ? null : () => _updateStatus(studentId, status),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? background : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : AppTheme.divider),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? color : AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      child: SafeArea(
        top: false,
        child: PrimaryButton(
          label: _isConfirmed ? 'Attendance Confirmed' : 'Confirm Attendance',
          icon: _isConfirmed
              ? Icons.check_circle_outline
              : Icons.fact_check_outlined,
          onPressed: _isConfirmed ? null : _confirmAttendance,
        ),
      ),
    );
  }
}
