import 'package:flutter/foundation.dart';

import '../../data/mock_attendance_data.dart';

class StudentProvider extends ChangeNotifier {
  List<MassStudent> _students = List<MassStudent>.of(
    MockAttendanceData.students,
  );

  final Map<String, bool> _studentStatuses = {};
  final Map<String, List<String>> _enrollmentHistory = {};

  List<MassClass> _classes = List<MassClass>.of(MockAttendanceData.classes);

  List<MassStudent> get students => List.unmodifiable(_students);

  List<MassClass> get classes => List.unmodifiable(_classes);

  int get totalStudents => _students.length;

  int get totalClasses => _classes.length;

  int get activeStudents =>
      _students.where((s) => isStudentActive(s.id)).length;

  int get inactiveStudents => totalStudents - activeStudents;

  bool isStudentActive(String id) {
    return _studentStatuses[id] ?? true;
  }

  List<String> getEnrollmentHistory(String studentId) {
    return List.unmodifiable(_enrollmentHistory[studentId] ?? []);
  }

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
      return _classes.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  void addStudent(MassStudent student) {
    final alreadyExists = _students.any(
      (existing) =>
          existing.id == student.id ||
          existing.studentId.toLowerCase() == student.studentId.toLowerCase(),
    );

    if (alreadyExists) {
      throw Exception('Student already exists.');
    }

    _students = [..._students, student];
    _studentStatuses[student.id] = true;

    _enrollmentHistory[student.id] = [
      '${student.className} - ${student.section}',
    ];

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

  void changeStudentClass({
    required String studentId,
    required String className,
    required String section,
  }) {
    final index = _students.indexWhere((student) => student.id == studentId);

    if (index == -1) return;

    final oldStudent = _students[index];

    final oldAssignment = '${oldStudent.className} - ${oldStudent.section}';

    final newAssignment = '$className - $section';

    if (oldAssignment == newAssignment) return;

    _enrollmentHistory.putIfAbsent(studentId, () => [oldAssignment]);

    _enrollmentHistory[studentId]!.add(newAssignment);

    _students[index] = MassStudent(
      id: oldStudent.id,
      name: oldStudent.name,
      fatherName: oldStudent.fatherName,
      rollNumber: oldStudent.rollNumber,
      className: className,
      section: section,
      studentId: oldStudent.studentId,
      initials: oldStudent.initials,
    );

    notifyListeners();
  }

  void setStudentStatus(String studentId, bool active) {
    if (getStudentById(studentId) == null) return;

    _studentStatuses[studentId] = active;
    notifyListeners();
  }

  void setMultipleStudentStatuses(List<String> studentIds, bool active) {
    for (final id in studentIds) {
      if (getStudentById(id) != null) {
        _studentStatuses[id] = active;
      }
    }

    notifyListeners();
  }

  void assignMultipleStudents({
    required List<String> studentIds,
    required String className,
    required String section,
  }) {
    for (final id in studentIds) {
      changeStudentClass(studentId: id, className: className, section: section);
    }
  }

  void refresh() {
    notifyListeners();
  }

  // Historical student records are intentionally not deleted.
  void removeStudent(String id) {
    throw UnsupportedError(
      'Student deletion is disabled to preserve academic history.',
    );
  }
}
