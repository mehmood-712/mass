import 'package:flutter/foundation.dart';

import '../../data/mock_attendance_data.dart';

class StudentProvider extends ChangeNotifier {
  List<MassStudent> _students = List<MassStudent>.of(
    MockAttendanceData.students,
  );
  List<MassClass> _classes = MockAttendanceData.classes;

  List<MassStudent> get students => List.unmodifiable(_students);
  List<MassClass> get classes => List.unmodifiable(_classes);

  int get totalStudents => _students.length;
  int get totalClasses => _classes.length;

  List<MassStudent> getStudentsByClass(String className) {
    return _students
        .where((student) => student.className == className)
        .toList();
  }

  MassStudent? getStudentById(String id) {
    try {
      return _students.firstWhere((student) => student.id == id);
    } catch (_) {
      return null;
    }
  }

  MassStudent? getStudentByStudentId(String studentId) {
    try {
      return _students.firstWhere((student) => student.studentId == studentId);
    } catch (_) {
      return null;
    }
  }

  MassClass? getClassById(String id) {
    try {
      return _classes.firstWhere((schoolClass) => schoolClass.id == id);
    } catch (_) {
      return null;
    }
  }

  void addStudent(MassStudent student) {
    final alreadyExists = _students.any(
      (existingStudent) =>
          existingStudent.id == student.id ||
          existingStudent.studentId == student.studentId,
    );

    if (alreadyExists) return;

    _students = [..._students, student];
    notifyListeners();
  }

  void updateStudent(MassStudent updatedStudent) {
    final index = _students.indexWhere(
      (student) => student.id == updatedStudent.id,
    );

    if (index == -1) return;

    _students[index] = updatedStudent;
    notifyListeners();
  }

  void removeStudent(String id) {
    _students = _students.where((student) => student.id != id).toList();

    notifyListeners();
  }
}
