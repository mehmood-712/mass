// ==========================================
// MASS UI DEMO - MOCK ATTENDANCE DATA
// ==========================================

// Student information
class MassStudent {
  final String id;
  final String name;
  final String fatherName;
  final String rollNumber;
  final String className;
  final String section;
  final String studentId;
  final String initials;

  const MassStudent({
    required this.id,
    required this.name,
    required this.fatherName,
    required this.rollNumber,
    required this.className,
    required this.section,
    required this.studentId,
    required this.initials,
  });
}

// Class information
class MassClass {
  final String id;
  final String name;
  final String section;
  final int totalStudents;

  const MassClass({
    required this.id,
    required this.name,
    required this.section,
    required this.totalStudents,
  });
}

// Attendance information
class MassAttendanceRecord {
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String className;
  final DateTime date;
  final String status;
  final String time;

  const MassAttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.className,
    required this.date,
    required this.status,
    required this.time,
  });
}

// Leave request information
class MassLeaveRequest {
  final String studentName;
  final String rollNumber;
  final String className;
  final DateTime leaveDate;
  final String reason;
  final String status;

  const MassLeaveRequest({
    required this.studentName,
    required this.rollNumber,
    required this.className,
    required this.leaveDate,
    required this.reason,
    required this.status,
  });
}

// ==========================================
// MOCK DATA COLLECTION
// ==========================================

class MockAttendanceData {
  MockAttendanceData._();

  // Demo teacher information
  static const String teacherName = 'Muhammad Ahmed';
  static const String schoolName = 'MASS Public School';

  // ==========================================
  // STUDENTS
  // ==========================================

  static const List<MassStudent> students = [
    // Original Supabase student: Hamza Yousaf
    MassStudent(
      id: '03a12210-06e6-4a26-8cfd-6ca5505b22f6',
      name: 'Hamza Yousaf',
      fatherName: 'Yousaf Ali',
      rollNumber: '01',
      className: 'Class 1',
      section: 'General',
      studentId: 'MASS-01-01-2025-001',
      initials: 'HY',
    ),

    // Existing demo students
    MassStudent(
      id: 'ST001',
      name: 'Ali Hassan',
      fatherName: 'Muhammad Hassan',
      rollNumber: '01',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-001',
      initials: 'AH',
    ),
    MassStudent(
      id: 'ST002',
      name: 'Ahmed Raza',
      fatherName: 'Raza Ali',
      rollNumber: '02',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-002',
      initials: 'AR',
    ),
    MassStudent(
      id: 'ST003',
      name: 'Usman Tariq',
      fatherName: 'Tariq Mehmood',
      rollNumber: '03',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-003',
      initials: 'UT',
    ),
    MassStudent(
      id: 'ST004',
      name: 'Hassan Ahmed',
      fatherName: 'Ahmed Khan',
      rollNumber: '04',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-004',
      initials: 'HA',
    ),
    MassStudent(
      id: 'ST005',
      name: 'Bilal Ahmad',
      fatherName: 'Ahmad Hussain',
      rollNumber: '05',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-005',
      initials: 'BA',
    ),
    MassStudent(
      id: 'ST006',
      name: 'Zainab Fatima',
      fatherName: 'Muhammad Aslam',
      rollNumber: '06',
      className: 'Class 5',
      section: 'General',
      studentId: 'MASS-01-05-2026-006',
      initials: 'ZF',
    ),
  ];

  // ==========================================
  // CLASSES
  // ==========================================

  static const List<MassClass> classes = [
    MassClass(
      id: 'CLS01',
      name: 'Class 1',
      section: 'General',
      totalStudents: 1,
    ),
    MassClass(
      id: 'CLS05',
      name: 'Class 5',
      section: 'General',
      totalStudents: 6,
    ),
    MassClass(
      id: 'CLS06',
      name: 'Class 6',
      section: 'General',
      totalStudents: 28,
    ),
    MassClass(
      id: 'CLS07',
      name: 'Class 7',
      section: 'General',
      totalStudents: 32,
    ),
    MassClass(
      id: 'CLS08',
      name: 'Class 8',
      section: 'General',
      totalStudents: 30,
    ),
  ];

  // ==========================================
  // ATTENDANCE RECORDS
  // ==========================================

  static final List<MassAttendanceRecord> attendanceRecords = [
    MassAttendanceRecord(
      studentId: 'ST001',
      studentName: 'Ali Hassan',
      rollNumber: '01',
      className: 'Class 5',
      date: DateTime.now(),
      status: 'Present',
      time: '09:05 AM',
    ),
    MassAttendanceRecord(
      studentId: 'ST002',
      studentName: 'Ahmed Raza',
      rollNumber: '02',
      className: 'Class 5',
      date: DateTime.now(),
      status: 'Present',
      time: '09:08 AM',
    ),
    MassAttendanceRecord(
      studentId: 'ST003',
      studentName: 'Usman Tariq',
      rollNumber: '03',
      className: 'Class 5',
      date: DateTime.now(),
      status: 'Absent',
      time: '--',
    ),
    MassAttendanceRecord(
      studentId: 'ST004',
      studentName: 'Hassan Ahmed',
      rollNumber: '04',
      className: 'Class 5',
      date: DateTime.now(),
      status: 'Leave',
      time: '--',
    ),
    MassAttendanceRecord(
      studentId: 'ST005',
      studentName: 'Bilal Ahmad',
      rollNumber: '05',
      className: 'Class 5',
      date: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Late',
      time: '09:25 AM',
    ),
    MassAttendanceRecord(
      studentId: 'ST006',
      studentName: 'Zainab Fatima',
      rollNumber: '06',
      className: 'Class 5',
      date: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Present',
      time: '08:55 AM',
    ),
  ];

  // ==========================================
  // LEAVE REQUESTS
  // ==========================================

  static final List<MassLeaveRequest> leaveRequests = [
    MassLeaveRequest(
      studentName: 'Hassan Ahmed',
      rollNumber: '04',
      className: 'Class 5',
      leaveDate: DateTime.now(),
      reason: 'Illness',
      status: 'Pending',
    ),
    MassLeaveRequest(
      studentName: 'Ali Hassan',
      rollNumber: '01',
      className: 'Class 5',
      leaveDate: DateTime.now().add(const Duration(days: 2)),
      reason: 'Out of Station',
      status: 'Pending',
    ),
    MassLeaveRequest(
      studentName: 'Zainab Fatima',
      rollNumber: '06',
      className: 'Class 5',
      leaveDate: DateTime.now().subtract(const Duration(days: 2)),
      reason: 'Emergency Leave',
      status: 'Approved',
    ),
  ];

  // ==========================================
  // STUDENT ATTENDANCE SUMMARY
  // ==========================================

  static const int totalPresent = 24;
  static const int totalAbsent = 3;
  static const int totalLeave = 2;
  static const double attendancePercentage = 82.75;
}
