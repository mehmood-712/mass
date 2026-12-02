import 'package:flutter/foundation.dart';

import '../../data/mock_attendance_data.dart';

class AttendanceProvider extends ChangeNotifier {
  List<MassAttendanceRecord> _attendanceRecords = List<MassAttendanceRecord>.of(
    MockAttendanceData.attendanceRecords,
  );

  List<MassAttendanceRecord> get attendanceRecords =>
      List.unmodifiable(_attendanceRecords);

  int get totalRecords => _attendanceRecords.length;

  List<MassAttendanceRecord> getRecordsByClass(String className) {
    return _attendanceRecords
        .where((record) => record.className == className)
        .toList();
  }

  List<MassAttendanceRecord> getRecordsByStudent(String studentId) {
    return _attendanceRecords
        .where((record) => record.studentId == studentId)
        .toList();
  }

  List<MassAttendanceRecord> getRecordsByDate(DateTime date) {
    return _attendanceRecords.where((record) {
      return record.date.year == date.year &&
          record.date.month == date.month &&
          record.date.day == date.day;
    }).toList();
  }

  int getCountByStatus(String status) {
    return _attendanceRecords
        .where((record) => record.status.toLowerCase() == status.toLowerCase())
        .length;
  }

  void addAttendanceRecord(MassAttendanceRecord record) {
    final alreadyExists = _attendanceRecords.any(
      (existingRecord) =>
          existingRecord.studentId == record.studentId &&
          existingRecord.date.year == record.date.year &&
          existingRecord.date.month == record.date.month &&
          existingRecord.date.day == record.date.day,
    );

    if (alreadyExists) return;

    _attendanceRecords = [..._attendanceRecords, record];
    notifyListeners();
  }

  void updateAttendanceStatus({
    required String studentId,
    required DateTime date,
    required String newStatus,
    required String newTime,
  }) {
    final index = _attendanceRecords.indexWhere(
      (record) =>
          record.studentId == studentId &&
          record.date.year == date.year &&
          record.date.month == date.month &&
          record.date.day == date.day,
    );

    if (index == -1) return;

    final oldRecord = _attendanceRecords[index];

    _attendanceRecords[index] = MassAttendanceRecord(
      studentId: oldRecord.studentId,
      studentName: oldRecord.studentName,
      rollNumber: oldRecord.rollNumber,
      className: oldRecord.className,
      date: oldRecord.date,
      status: newStatus,
      time: newTime,
    );

    notifyListeners();
  }

  void clearAttendanceRecords() {
    _attendanceRecords = [];
    notifyListeners();
  }
}
