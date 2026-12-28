// ATTENDANCE PREVIEW: Review & Confirmation

import 'package:flutter/material.dart';

import '../../../data/mock_attendance_data.dart';
import '../../../theme/app_theme.dart';

Future<bool> showAttendancePreviewDialog({
  required BuildContext context,
  required String className,
  required String section,
  required String subject,
  required String period,
  required String date,
  required int totalStudents,
  required int presentCount,
  required int absentCount,
  required int lateCount,
  required int leaveCount,
  required int unmarkedCount,
  required double attendancePercentage,
  required bool allMarked,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.fact_check_outlined, color: AppTheme.primary),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Attendance Preview', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPreviewInfo('Class', className),
              _buildPreviewInfo('Section', section),
              _buildPreviewInfo('Subject', subject),
              _buildPreviewInfo('Period', period),
              _buildPreviewInfo('Date', date),

              const Divider(height: 24),

              const Text(
                'Attendance Summary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),

              const SizedBox(height: 12),

              _buildPreviewCount(
                'Total Students',
                totalStudents,
                Colors.blueGrey,
              ),
              _buildPreviewCount('Present', presentCount, Colors.green),
              _buildPreviewCount('Absent', absentCount, Colors.red),
              _buildPreviewCount('Late', lateCount, Colors.orange),
              _buildPreviewCount('Leave', leaveCount, Colors.blue),
              _buildPreviewCount('Unmarked', unmarkedCount, Colors.grey),

              const Divider(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Attendance Percentage',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${attendancePercentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (!allMarked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$unmarkedCount student(s) still have unmarked attendance. '
                          'Please mark every student before continuing.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.green),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'All students have an attendance status.',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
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
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Back to Attendance'),
          ),
          ElevatedButton.icon(
            onPressed: allMarked
                ? () {
                    Navigator.pop(dialogContext, true);
                  }
                : null,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Continue'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

Widget _buildPreviewInfo(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

Widget _buildPreviewCount(String label, int count, Color color) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
        Text(
          count.toString(),
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    ),
  );
}

Future<void> showStudentDetailsDialog({
  required BuildContext context,
  required MassStudent student,
  required String status,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Student Details', style: TextStyle(fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.10),
              child: Text(
                student.initials,
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),

            const SizedBox(height: 14),

            Text(
              student.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            _buildStudentInfo('Student ID', student.studentId),
            _buildStudentInfo('Roll Number', student.rollNumber),

            _buildStudentInfo('Attendance Status', status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

Widget _buildStudentInfo(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

// Next file connection: File 7 ka AttendanceBottomAction, File 1 ke save, preview, edit aur discard callbacks ko action buttons ke zariye connect karega.
