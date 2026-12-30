import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../features/student/student_provider.dart';
import '../../data/mock_attendance_data.dart';

class _AttendanceDemoRow {
  final String student;
  final String studentId;
  final String schoolClass;
  final String section;
  final int present;
  final int absent;
  final int late;
  final int leave;

  const _AttendanceDemoRow({
    required this.student,
    required this.studentId,
    required this.schoolClass,
    required this.section,
    required this.present,
    required this.absent,
    required this.late,
    required this.leave,
  });

  int get total => present + absent + late + leave;

  double get percentage => total == 0 ? 0 : (present + late) / total * 100;
}

class _TeacherDemoRow {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String status;
  final List<String> classes;

  const _TeacherDemoRow({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.status,
    required this.classes,
  });
}

class _GeneratedReport {
  final String name;
  final String category;
  final DateTime generatedAt;
  final int records;

  const _GeneratedReport({
    required this.name,
    required this.category,
    required this.generatedAt,
    required this.records,
  });
}

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  int _selectedTab = 0;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _reportNameController = TextEditingController(
    text: 'School Report',
  );

  final List<String> _tabs = [
    'Overview',
    'Attendance',
    'Students',
    'Teachers',
    'Reports',
  ];

  final List<String> _attendanceTypes = [
    'Daily Attendance Report',
    'Weekly Attendance Report',
    'Monthly Attendance Report',
    'Class-wise Attendance Report',
    'Student-wise Attendance Report',
    'Teacher Attendance Report',
    'Subject-wise Attendance Report',
    'Late Arrival Report',
    'Absent Students Report',
    'Leave Attendance Report',
  ];

  final List<String> _studentTypes = [
    'Complete Student List',
    'Class-wise Student List',
    'Section-wise Student List',
    'New Admissions Report',
    'Active Students Report',
    'Inactive Students Report',
    'Student Attendance Summary',
    'Student Leave History',
    'Student Profile Report',
    'Class Transfer Report',
  ];

  final List<String> _teacherTypes = [
    'Complete Teacher List',
    'Active Teachers',
    'Inactive Teachers',
    'Teacher-wise Subject Allocation',
    'Teacher-wise Class Allocation',
    'Teacher Attendance Report',
    'Teacher Joining Report',
    'Teacher Workload Report',
    'Teacher Leave Report',
  ];

  final List<String> _categories = [
    'Attendance',
    'Students',
    'Teachers',
    'Classes',
    'Admissions',
    'Leave Requests',
  ];

  final List<String> _sections = ['All', 'A', 'B', 'General'];

  final List<String> _statuses = [
    'All',
    'Present',
    'Absent',
    'Late',
    'Leave',
    'Active',
    'Inactive',
  ];

  final List<_AttendanceDemoRow> _attendanceRows = const [
    _AttendanceDemoRow(
      student: 'Hamza Yousaf',
      studentId: 'MASS-01-01-2025-001',
      schoolClass: 'Class 1',
      section: 'General',
      present: 22,
      absent: 2,
      late: 1,
      leave: 0,
    ),
    _AttendanceDemoRow(
      student: 'Ali Ahmed',
      studentId: 'ST001',
      schoolClass: 'Class 1',
      section: 'General',
      present: 20,
      absent: 4,
      late: 1,
      leave: 0,
    ),
    _AttendanceDemoRow(
      student: 'Sara Khan',
      studentId: 'ST002',
      schoolClass: 'Class 2',
      section: 'General',
      present: 23,
      absent: 1,
      late: 0,
      leave: 1,
    ),
    _AttendanceDemoRow(
      student: 'Ahmed Raza',
      studentId: 'ST003',
      schoolClass: 'Class 5',
      section: 'General',
      present: 19,
      absent: 3,
      late: 2,
      leave: 1,
    ),
  ];

  final List<_TeacherDemoRow> _teachers = const [
    _TeacherDemoRow(
      id: 'TCH-001',
      name: 'Muhammad Hamza',
      email: 'hamza@mass.edu.pk',
      subject: 'English',
      status: 'Active',
      classes: ['Class 1', 'Class 2'],
    ),
    _TeacherDemoRow(
      id: 'TCH-002',
      name: 'Ayesha Siddiqua',
      email: 'ayesha@mass.edu.pk',
      subject: 'Urdu',
      status: 'Active',
      classes: ['Class 3', 'Class 4'],
    ),
    _TeacherDemoRow(
      id: 'TCH-003',
      name: 'Usman Ghani',
      email: 'usman@mass.edu.pk',
      subject: 'Mathematics',
      status: 'Active',
      classes: ['Class 5', 'Class 6'],
    ),
    _TeacherDemoRow(
      id: 'TCH-004',
      name: 'Fatima Zahra',
      email: 'fatima@mass.edu.pk',
      subject: 'Science',
      status: 'Active',
      classes: ['Class 7'],
    ),
    _TeacherDemoRow(
      id: 'TCH-005',
      name: 'Bilal Ahmed',
      email: 'bilal@mass.edu.pk',
      subject: 'Islamiat',
      status: 'Inactive',
      classes: ['Class 8'],
    ),
    _TeacherDemoRow(
      id: 'TCH-006',
      name: 'Zainab Noor',
      email: 'zainab@mass.edu.pk',
      subject: 'Social Studies',
      status: 'Active',
      classes: ['Class 1', 'Class 5'],
    ),
  ];

  final List<_GeneratedReport> _history = [];

  String _category = 'Attendance';
  String _reportType = 'Daily Attendance Report';
  String _attendanceStatus = 'All';
  String _studentStatus = 'All';
  String _teacherStatus = 'All';
  String _selectedClass = 'All';
  String _selectedSection = 'All';
  String _sortBy = 'Name';
  String _sortDirection = 'Ascending';
  String _datePreset = 'This Month';

  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();

  int _pageSize = 10;
  int _currentPage = 0;

  bool _reportGenerated = false;
  bool _isPreparing = false;

  List<String> get _classes {
    final provider = context.read<StudentProvider>();
    final names = provider.classes.map((item) => item.name).toSet().toList();
    return ['All', ...names];
  }

  String _date(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year}';
  }

  String _dateTime(DateTime value) {
    return '${_date(value)} '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _reportNameController.dispose();
    super.dispose();
  }

  void _changeCategory(String value) {
    setState(() {
      _category = value;
      _reportType = _typesForCategory(value).first;
      _reportGenerated = false;
    });
  }

  List<String> _typesForCategory(String category) {
    switch (category) {
      case 'Attendance':
        return _attendanceTypes;
      case 'Students':
        return _studentTypes;
      case 'Teachers':
        return _teacherTypes;
      case 'Classes':
        return [
          'Complete Class List',
          'Class-wise Student Strength',
          'Class Teacher Allocation',
          'Class Subject Allocation',
        ];
      case 'Admissions':
        return [
          'New Admissions',
          'Admissions by Class',
          'Admission Date Summary',
        ];
      default:
        return [
          'All Leave Requests',
          'Pending Leave Requests',
          'Approved Leave Requests',
          'Rejected Leave Requests',
        ];
    }
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (range == null || !mounted) return;

    setState(() {
      _startDate = range.start;
      _endDate = range.end;
      _datePreset = 'Custom';
      _reportGenerated = false;
    });
  }

  void _applyDatePreset(String preset) {
    final now = DateTime.now();

    setState(() {
      _datePreset = preset;

      if (preset == 'Today') {
        _startDate = DateTime(now.year, now.month, now.day);
        _endDate = now;
      } else if (preset == 'This Week') {
        _startDate = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));
        _endDate = now;
      } else if (preset == 'This Month') {
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = now;
      } else if (preset == 'This Year') {
        _startDate = DateTime(now.year, 1, 1);
        _endDate = now;
      }

      _reportGenerated = false;
    });
  }

  void _clearFilters() {
    setState(() {
      _attendanceStatus = 'All';
      _studentStatus = 'All';
      _teacherStatus = 'All';
      _selectedClass = 'All';
      _selectedSection = 'All';
      _searchController.clear();
      _sortBy = 'Name';
      _sortDirection = 'Ascending';
      _currentPage = 0;
      _applyDatePreset('This Month');
    });
  }

  int get _totalPresent =>
      _attendanceRows.fold(0, (sum, row) => sum + row.present);

  int get _totalAbsent =>
      _attendanceRows.fold(0, (sum, row) => sum + row.absent);

  int get _totalLate => _attendanceRows.fold(0, (sum, row) => sum + row.late);

  int get _totalLeave => _attendanceRows.fold(0, (sum, row) => sum + row.leave);

  int get _totalAttendance =>
      _totalPresent + _totalAbsent + _totalLate + _totalLeave;

  double get _attendancePercentage {
    final total = _totalPresent + _totalAbsent + _totalLate + _totalLeave;
    if (total == 0) return 0;
    return (_totalPresent + _totalLate) / total * 100;
  }

  int get _activeTeachers =>
      _teachers.where((item) => item.status == 'Active').length;

  int get _inactiveTeachers =>
      _teachers.where((item) => item.status == 'Inactive').length;

  int get _subjectAssignments => _teachers.length;

  int get _classAssignments =>
      _teachers.fold(0, (sum, item) => sum + item.classes.length);

  List<_AttendanceDemoRow> get _filteredAttendance {
    final query = _searchController.text.trim().toLowerCase();

    return _attendanceRows.where((row) {
      final matchesSearch =
          row.student.toLowerCase().contains(query) ||
          row.studentId.toLowerCase().contains(query);

      final matchesClass =
          _selectedClass == 'All' || row.schoolClass == _selectedClass;

      final matchesSection =
          _selectedSection == 'All' || row.section == _selectedSection;

      final matchesStatus =
          _attendanceStatus == 'All' ||
          (_attendanceStatus == 'Present' && row.present > 0) ||
          (_attendanceStatus == 'Absent' && row.absent > 0) ||
          (_attendanceStatus == 'Late' && row.late > 0) ||
          (_attendanceStatus == 'Leave' && row.leave > 0);

      return matchesSearch && matchesClass && matchesSection && matchesStatus;
    }).toList();
  }

  List<MassStudent> _filteredStudents(List<MassStudent> students) {
    final query = _searchController.text.trim().toLowerCase();

    final result = students.where((student) {
      final matchesSearch =
          student.name.toLowerCase().contains(query) ||
          student.studentId.toLowerCase().contains(query) ||
          student.id.toLowerCase().contains(query);

      final matchesClass =
          _selectedClass == 'All' || student.className == _selectedClass;

      final matchesSection =
          _selectedSection == 'All' || student.section == _selectedSection;

      return matchesSearch && matchesClass && matchesSection;
    }).toList();

    if (_sortBy == 'Name') {
      result.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'Class') {
      result.sort((a, b) => a.className.compareTo(b.className));
    } else if (_sortBy == 'Student ID') {
      result.sort((a, b) => a.studentId.compareTo(b.studentId));
    }

    if (_sortDirection == 'Descending') {
      return result.reversed.toList();
    }

    return result;
  }

  List<_TeacherDemoRow> get _filteredTeachers {
    final query = _searchController.text.trim().toLowerCase();

    final result = _teachers.where((teacher) {
      final matchesSearch =
          teacher.name.toLowerCase().contains(query) ||
          teacher.id.toLowerCase().contains(query) ||
          teacher.email.toLowerCase().contains(query);

      final matchesStatus =
          _teacherStatus == 'All' || teacher.status == _teacherStatus;

      final matchesClass =
          _selectedClass == 'All' || teacher.classes.contains(_selectedClass);

      return matchesSearch && matchesStatus && matchesClass;
    }).toList();

    if (_sortBy == 'Name') {
      result.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'Class') {
      result.sort((a, b) => a.classes.length.compareTo(b.classes.length));
    }

    if (_sortDirection == 'Descending') {
      return result.reversed.toList();
    }

    return result;
  }

  Future<void> _generateReport() async {
    if (_reportNameController.text.trim().isEmpty) {
      _message('Please enter a report name.');
      return;
    }

    if (_endDate.isBefore(_startDate)) {
      _message('End date cannot be earlier than start date.');
      return;
    }

    setState(() {
      _isPreparing = true;
      _reportGenerated = false;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final recordCount = _category == 'Attendance'
        ? _filteredAttendance.length
        : _category == 'Students'
        ? context.read<StudentProvider>().students.length
        : _category == 'Teachers'
        ? _filteredTeachers.length
        : 0;

    setState(() {
      _history.insert(
        0,
        _GeneratedReport(
          name: _reportNameController.text.trim(),
          category: _category,
          generatedAt: DateTime.now(),
          records: recordCount,
        ),
      );
      _reportGenerated = true;
      _isPreparing = false;
      _selectedTab = 4;
    });

    _message('Report preview generated.');
  }

  String _csvEscape(String value) {
    return '"${value.replaceAll('"', '""')}"';
  }

  String _buildCsv() {
    if (_category == 'Attendance') {
      final rows = _filteredAttendance;
      final buffer = StringBuffer();
      buffer.writeln(
        'Student,Student ID,Class,Section,Present,Absent,Late,Leave,Percentage',
      );

      for (final row in rows) {
        buffer.writeln(
          [
            _csvEscape(row.student),
            _csvEscape(row.studentId),
            _csvEscape(row.schoolClass),
            _csvEscape(row.section),
            row.present,
            row.absent,
            row.late,
            row.leave,
            row.percentage.toStringAsFixed(1),
          ].join(','),
        );
      }

      return buffer.toString();
    }

    if (_category == 'Students') {
      final students = _filteredStudents(
        context.read<StudentProvider>().students,
      );
      final buffer = StringBuffer();
      buffer.writeln('Name,Student ID,Roll Number,Class,Section');

      for (final student in students) {
        buffer.writeln(
          [
            _csvEscape(student.name),
            _csvEscape(student.studentId),
            _csvEscape(student.rollNumber),
            _csvEscape(student.className),
            _csvEscape(student.section),
          ].join(','),
        );
      }

      return buffer.toString();
    }

    if (_category == 'Teachers') {
      final buffer = StringBuffer();
      buffer.writeln('Teacher ID,Name,Email,Subject,Status,Classes');

      for (final teacher in _filteredTeachers) {
        buffer.writeln(
          [
            _csvEscape(teacher.id),
            _csvEscape(teacher.name),
            _csvEscape(teacher.email),
            _csvEscape(teacher.subject),
            _csvEscape(teacher.status),
            _csvEscape(teacher.classes.join(' | ')),
          ].join(','),
        );
      }

      return buffer.toString();
    }

    return 'Report Category,${_csvEscape(_category)}\n'
        'Report Type,${_csvEscape(_reportType)}\n'
        'Start Date,${_date(_startDate)}\n'
        'End Date,${_date(_endDate)}\n'
        'Note,No connected records available for this category in demo mode.';
  }

  Future<void> _copyCsv() async {
    await Clipboard.setData(ClipboardData(text: _buildCsv()));
    _message('CSV data copied. Paste it into Excel or a spreadsheet.');
  }

  void _showExportNotAvailable(String format) {
    _message(
      '$format export requires an export package. '
      'It has not been enabled in this demo version.',
    );
  }

  void _showHistoryPreview(_GeneratedReport report) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(report.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detail('Category', report.category),
            _detail('Generated', _dateTime(report.generatedAt)),
            _detail('Records', report.records.toString()),
            const SizedBox(height: 12),
            const Text(
              'This is a local demo history entry. '
              'The original report data is not permanently stored.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHistory(_GeneratedReport report) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Report History'),
        content: Text('Delete "${report.name}" from local history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => _history.remove(report));
      _message('History entry deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Generate Reports'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh current screen',
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildOverviewTab(),
          _buildAttendanceTab(),
          _buildStudentsTab(),
          _buildTeachersTab(),
          _buildReportsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedTab = index;
            _searchController.clear();
            _currentPage = 0;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            activeIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Students',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Teachers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            activeIcon: Icon(Icons.description),
            label: 'Reports',
          ),
        ],
      ),
    );
  }

  // =========================================================
  // OVERVIEW TAB
  // =========================================================

  Widget _buildOverviewTab() {
    return Consumer<StudentProvider>(
      builder: (context, studentProvider, child) {
        final totalStudents = studentProvider.students.length;
        final totalClasses = studentProvider.classes.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeading(
              'School Reporting Overview',
              'Summary of available demo records',
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width >= 850 ? 3 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.65,
              children: [
                _statCard(
                  'Total Students',
                  totalStudents.toString(),
                  Icons.school_outlined,
                  AppTheme.primary,
                ),
                _statCard(
                  'Total Teachers',
                  _teachers.length.toString(),
                  Icons.people_outline,
                  Colors.purple,
                ),
                _statCard(
                  'Total Classes',
                  totalClasses.toString(),
                  Icons.meeting_room_outlined,
                  Colors.teal,
                ),
                _statCard(
                  'Attendance Rate',
                  '${_attendancePercentage.toStringAsFixed(1)}%',
                  Icons.fact_check_outlined,
                  Colors.green,
                ),
                _statCard(
                  'Present Records',
                  _totalPresent.toString(),
                  Icons.check_circle_outline,
                  Colors.green,
                ),
                _statCard(
                  'Absent Records',
                  _totalAbsent.toString(),
                  Icons.cancel_outlined,
                  Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionHeading(
              'Attendance Analytics',
              'Illustrative sample attendance figures',
            ),
            const SizedBox(height: 12),
            _chartCard(
              title: 'Monthly Attendance Trend',
              subtitle: 'Sample percentages — not historical database data',
              values: const {
                'Jan': 78,
                'Feb': 82,
                'Mar': 75,
                'Apr': 88,
                'May': 84,
                'Jun': 91,
              },
            ),
            const SizedBox(height: 12),
            _chartCard(
              title: 'Attendance Status Distribution',
              subtitle: 'Based on the sample attendance rows below',
              values: {
                'Present': _totalPresent.toDouble(),
                'Absent': _totalAbsent.toDouble(),
                'Late': _totalLate.toDouble(),
                'Leave': _totalLeave.toDouble(),
              },
            ),
            const SizedBox(height: 12),
            _chartCard(
              title: 'Class-wise Student Distribution',
              subtitle: 'Based on current StudentProvider records',
              values: _studentClassDistribution(studentProvider.students),
            ),
            const SizedBox(height: 22),
            _sectionHeading('Quick Report Actions', 'Open a report section'),
            const SizedBox(height: 10),
            _quickAction(
              'Daily Attendance Report',
              'View attendance report filters and sample records',
              Icons.today,
              () => setState(() {
                _category = 'Attendance';
                _reportType = 'Daily Attendance Report';
                _selectedTab = 1;
              }),
            ),
            _quickAction(
              'Monthly Attendance Report',
              'Prepare a monthly attendance preview',
              Icons.calendar_month,
              () => setState(() {
                _category = 'Attendance';
                _reportType = 'Monthly Attendance Report';
                _applyDatePreset('This Month');
                _selectedTab = 1;
              }),
            ),
            _quickAction(
              'Student Report',
              'Browse available student records',
              Icons.school,
              () => setState(() => _selectedTab = 2),
            ),
            _quickAction(
              'Teacher Report',
              'Browse teacher and assignment information',
              Icons.people,
              () => setState(() => _selectedTab = 3),
            ),
            const SizedBox(height: 22),
            _sectionHeading('Recent Generated Reports', 'Local demo history'),
            const SizedBox(height: 8),
            if (_history.isEmpty)
              _emptyState(
                'No reports generated yet',
                'Generated report previews will appear here.',
                Icons.description_outlined,
              )
            else
              ..._history.take(3).map((report) => _historyCard(report)),
            const SizedBox(height: 16),
            _demoNotice(),
          ],
        );
      },
    );
  }

  Map<String, double> _studentClassDistribution(List<MassStudent> students) {
    final result = <String, double>{};

    for (final student in students) {
      result[student.className] = (result[student.className] ?? 0) + 1;
    }

    return result;
  }

  // =========================================================
  // ATTENDANCE TAB
  // =========================================================

  Widget _buildAttendanceTab() {
    final rows = _filteredAttendance;

    return Column(
      children: [
        _tabIntro(
          'Attendance Reports',
          'Daily, weekly, monthly and student-wise attendance',
        ),
        _filterPanel(
          children: [
            _dropdown(
              label: 'Report Type',
              value: _reportType,
              items: _attendanceTypes,
              onChanged: (value) => setState(() {
                _reportType = value;
              }),
            ),
            _dropdown(
              label: 'Date Preset',
              value: _datePreset,
              items: const [
                'Today',
                'This Week',
                'This Month',
                'This Year',
                'Custom',
              ],
              onChanged: (value) {
                if (value == 'Custom') {
                  _pickDateRange();
                } else {
                  _applyDatePreset(value);
                }
              },
            ),
            _dateRangeTile(),
            _dropdown(
              label: 'Class',
              value: _selectedClass,
              items: _classes,
              onChanged: (value) => setState(() {
                _selectedClass = value;
              }),
            ),
            _dropdown(
              label: 'Section',
              value: _selectedSection,
              items: _sections,
              onChanged: (value) => setState(() {
                _selectedSection = value;
              }),
            ),
            _dropdown(
              label: 'Attendance Status',
              value: _attendanceStatus,
              items: _statuses.take(5).toList(),
              onChanged: (value) => setState(() {
                _attendanceStatus = value;
              }),
            ),
          ],
        ),
        _searchField('Search student name or ID...'),
        _filterActions(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _sectionHeading('Attendance Summary', 'Sample report totals'),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width >= 700
                    ? 3
                    : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.0,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: [
                  _miniStat('Records', _totalAttendance.toString()),
                  _miniStat(
                    'Present',
                    _totalPresent.toString(),
                    color: Colors.green,
                  ),
                  _miniStat(
                    'Absent',
                    _totalAbsent.toString(),
                    color: Colors.red,
                  ),
                  _miniStat(
                    'Late',
                    _totalLate.toString(),
                    color: Colors.orange,
                  ),
                  _miniStat(
                    'Leave',
                    _totalLeave.toString(),
                    color: Colors.blue,
                  ),
                  _miniStat(
                    'Attendance',
                    '${_attendancePercentage.toStringAsFixed(1)}%',
                    color: Colors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _sectionHeading('Attendance Records', '${rows.length} rows'),
              const SizedBox(height: 10),
              if (rows.isEmpty)
                _emptyState(
                  'No attendance records found',
                  'Try changing the selected filters.',
                  Icons.fact_check_outlined,
                )
              else
                _attendanceTable(rows),
              const SizedBox(height: 14),
              _demoNotice(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _attendanceTable(List<_AttendanceDemoRow> rows) {
    final wide = MediaQuery.of(context).size.width >= 800;

    if (wide) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            AppTheme.primary.withOpacity(0.08),
          ),
          columns: const [
            DataColumn(label: Text('Student')),
            DataColumn(label: Text('Class')),
            DataColumn(label: Text('Present')),
            DataColumn(label: Text('Absent')),
            DataColumn(label: Text('Late')),
            DataColumn(label: Text('Leave')),
            DataColumn(label: Text('%')),
          ],
          rows: rows.map((row) {
            return DataRow(
              cells: [
                DataCell(Text(row.student)),
                DataCell(Text(row.schoolClass)),
                DataCell(Text(row.present.toString())),
                DataCell(Text(row.absent.toString())),
                DataCell(Text(row.late.toString())),
                DataCell(Text(row.leave.toString())),
                DataCell(Text('${row.percentage.toStringAsFixed(0)}%')),
              ],
            );
          }).toList(),
        ),
      );
    }

    return Column(
      children: rows.map((row) {
        return Card(
          color: AppTheme.surface,
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.student,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    _statusBadge(
                      '${row.percentage.toStringAsFixed(0)}%',
                      Colors.green,
                    ),
                  ],
                ),
                Text(
                  '${row.studentId} • ${row.schoolClass} • ${row.section}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const Divider(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    _countLabel('Present', row.present, Colors.green),
                    _countLabel('Absent', row.absent, Colors.red),
                    _countLabel('Late', row.late, Colors.orange),
                    _countLabel('Leave', row.leave, Colors.blue),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // =========================================================
  // STUDENTS TAB
  // =========================================================

  Widget _buildStudentsTab() {
    return Consumer<StudentProvider>(
      builder: (context, provider, child) {
        final students = _filteredStudents(provider.students);

        return Column(
          children: [
            _tabIntro(
              'Student Reports',
              'Student lists, class distribution and profile information',
            ),
            _filterPanel(
              children: [
                _dropdown(
                  label: 'Student Report Type',
                  value: _reportType,
                  items: _studentTypes,
                  onChanged: (value) => setState(() {
                    _reportType = value;
                  }),
                ),
                _dropdown(
                  label: 'Class',
                  value: _selectedClass,
                  items: _classes,
                  onChanged: (value) => setState(() {
                    _selectedClass = value;
                  }),
                ),
                _dropdown(
                  label: 'Section',
                  value: _selectedSection,
                  items: _sections,
                  onChanged: (value) => setState(() {
                    _selectedSection = value;
                  }),
                ),
                _dropdown(
                  label: 'Student Status',
                  value: _studentStatus,
                  items: const ['All', 'Active', 'Inactive'],
                  onChanged: (value) => setState(() {
                    _studentStatus = value;
                  }),
                ),
              ],
            ),
            _searchField('Search student name or student ID...'),
            _sortControls(),
            _filterActions(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _sectionHeading(
                    'Student Summary',
                    'Current StudentProvider records',
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width >= 700
                        ? 3
                        : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _miniStat(
                        'Total Students',
                        provider.students.length.toString(),
                      ),
                      _miniStat('Filtered', students.length.toString()),
                      _miniStat('Classes', provider.classes.length.toString()),
                      _miniStat('Male', 'N/A', color: Colors.blue),
                      _miniStat('Female', 'N/A', color: Colors.purple),
                      _miniStat('Admissions', 'N/A', color: Colors.teal),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _sectionHeading(
                    'Student Records',
                    '${students.length} found',
                  ),
                  const SizedBox(height: 10),
                  if (students.isEmpty)
                    _emptyState(
                      'No students found',
                      'There are no matching student records.',
                      Icons.school_outlined,
                    )
                  else
                    _studentTable(students),
                  const SizedBox(height: 12),
                  _demoNotice(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _studentTable(List<MassStudent> students) {
    final wide = MediaQuery.of(context).size.width >= 800;
    final pageCount = (students.length / _pageSize).ceil();
    final safePage = pageCount == 0 ? 0 : _currentPage.clamp(0, pageCount - 1);

    final start = safePage * _pageSize;
    final end = (start + _pageSize).clamp(0, students.length);
    final pageItems = students.sublist(start, end);

    return Column(
      children: [
        if (wide)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                AppTheme.primary.withOpacity(0.08),
              ),
              columns: const [
                DataColumn(label: Text('Student')),
                DataColumn(label: Text('Student ID')),
                DataColumn(label: Text('Roll No.')),
                DataColumn(label: Text('Class')),
                DataColumn(label: Text('Section')),
              ],
              rows: pageItems.map((student) {
                return DataRow(
                  cells: [
                    DataCell(Text(student.name)),
                    DataCell(Text(student.studentId)),
                    DataCell(Text(student.rollNumber)),
                    DataCell(Text(student.className)),
                    DataCell(Text(student.section)),
                  ],
                );
              }).toList(),
            ),
          )
        else
          ...pageItems.map((student) {
            return Card(
              color: AppTheme.surface,
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                  child: Text(
                    student.initials,
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  student.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${student.studentId}\n'
                  '${student.className} • ${student.section} • '
                  'Roll ${student.rollNumber}',
                ),
                isThreeLine: true,
              ),
            );
          }),
        const SizedBox(height: 10),
        _pagination(students.length),
      ],
    );
  }

  // =========================================================
  // TEACHERS TAB
  // =========================================================

  Widget _buildTeachersTab() {
    final teachers = _filteredTeachers;

    return Column(
      children: [
        _tabIntro(
          'Teacher Reports',
          'Teacher profiles, allocations and workload overview',
        ),
        _filterPanel(
          children: [
            _dropdown(
              label: 'Teacher Report Type',
              value: _reportType,
              items: _teacherTypes,
              onChanged: (value) => setState(() {
                _reportType = value;
              }),
            ),
            _dropdown(
              label: 'Employment Status',
              value: _teacherStatus,
              items: const ['All', 'Active', 'Inactive'],
              onChanged: (value) => setState(() {
                _teacherStatus = value;
              }),
            ),
            _dropdown(
              label: 'Class',
              value: _selectedClass,
              items: _classes,
              onChanged: (value) => setState(() {
                _selectedClass = value;
              }),
            ),
          ],
        ),
        _searchField('Search teacher name, ID or email...'),
        _sortControls(),
        _filterActions(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _sectionHeading('Teacher Summary', 'Local teacher demo records'),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width >= 700
                    ? 3
                    : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: [
                  _miniStat('Total Teachers', _teachers.length.toString()),
                  _miniStat(
                    'Active',
                    _activeTeachers.toString(),
                    color: Colors.green,
                  ),
                  _miniStat(
                    'Inactive',
                    _inactiveTeachers.toString(),
                    color: Colors.orange,
                  ),
                  _miniStat(
                    'Subject Assignments',
                    _subjectAssignments.toString(),
                  ),
                  _miniStat('Class Assignments', _classAssignments.toString()),
                ],
              ),
              const SizedBox(height: 18),
              _sectionHeading('Teacher Records', '${teachers.length} found'),
              const SizedBox(height: 10),
              if (teachers.isEmpty)
                _emptyState(
                  'No teachers found',
                  'Try changing your filters.',
                  Icons.people_outline,
                )
              else
                ...teachers.map(_teacherCard),
              const SizedBox(height: 12),
              _demoNotice(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _teacherCard(_TeacherDemoRow teacher) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                  child: Text(
                    teacher.name.substring(0, 1),
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        teacher.id,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(
                  teacher.status,
                  teacher.status == 'Active' ? Colors.green : Colors.orange,
                ),
              ],
            ),
            const Divider(height: 22),
            _infoLine(Icons.email_outlined, teacher.email),
            _infoLine(Icons.menu_book_outlined, teacher.subject),
            _infoLine(
              Icons.class_outlined,
              teacher.classes.isEmpty
                  ? 'No classes assigned'
                  : teacher.classes.join(', '),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // REPORT GENERATOR TAB
  // =========================================================

  Widget _buildReportsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionHeading(
          'Generate & Export Reports',
          'Configure, preview and manage report history',
        ),
        const SizedBox(height: 14),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeading('1. Report Configuration', ''),
              const SizedBox(height: 14),
              TextField(
                controller: _reportNameController,
                decoration: const InputDecoration(
                  labelText: 'Report Name',
                  hintText: 'Enter report name',
                  prefixIcon: Icon(Icons.edit_document),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Report Category',
                value: _category,
                items: _categories,
                onChanged: _changeCategory,
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Report Type',
                value: _reportType,
                items: _typesForCategory(_category),
                onChanged: (value) => setState(() {
                  _reportType = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Date Preset',
                value: _datePreset,
                items: const [
                  'Today',
                  'This Week',
                  'This Month',
                  'This Year',
                  'Custom',
                ],
                onChanged: (value) {
                  if (value == 'Custom') {
                    _pickDateRange();
                  } else {
                    _applyDatePreset(value);
                  }
                },
              ),
              const SizedBox(height: 8),
              _dateRangeTile(),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Class',
                value: _selectedClass,
                items: _classes,
                onChanged: (value) => setState(() {
                  _selectedClass = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Section',
                value: _selectedSection,
                items: _sections,
                onChanged: (value) => setState(() {
                  _selectedSection = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Status',
                value: _attendanceStatus,
                items: _statuses,
                onChanged: (value) => setState(() {
                  _attendanceStatus = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Sort By',
                value: _sortBy,
                items: const [
                  'Name',
                  'Date',
                  'Class',
                  'Student ID',
                  'Percentage',
                ],
                onChanged: (value) => setState(() {
                  _sortBy = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Sort Direction',
                value: _sortDirection,
                items: const ['Ascending', 'Descending'],
                onChanged: (value) => setState(() {
                  _sortDirection = value;
                  _reportGenerated = false;
                }),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear All Filters'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPreparing ? null : _generateReport,
                  icon: _isPreparing
                      ? const SizedBox(
                          height: 17,
                          width: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.analytics_outlined),
                  label: Text(
                    _isPreparing ? 'Preparing Report...' : 'Generate Report',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _sectionHeading('2. Report Preview', 'Preview before export'),
        const SizedBox(height: 10),
        if (!_reportGenerated)
          _emptyState(
            'No preview available',
            'Complete the configuration and tap Generate Report.',
            Icons.preview_outlined,
          )
        else
          _buildReportPreview(),
        const SizedBox(height: 18),
        _sectionHeading('3. Export Options', 'Available demo actions'),
        const SizedBox(height: 10),
        _exportPanel(),
        const SizedBox(height: 20),
        _sectionHeading('4. Report History', 'Generated during this session'),
        const SizedBox(height: 10),
        if (_history.isEmpty)
          _emptyState(
            'No report history',
            'Your generated reports will appear here.',
            Icons.history,
          )
        else
          ..._history.map(_historyCard),
        const SizedBox(height: 14),
        _demoNotice(),
      ],
    );
  }

  Widget _buildReportPreview() {
    final count = _category == 'Attendance'
        ? _filteredAttendance.length
        : _category == 'Students'
        ? context.read<StudentProvider>().students.length
        : _category == 'Teachers'
        ? _filteredTeachers.length
        : 0;

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _reportNameController.text.trim(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _statusBadge('Preview Ready', Colors.green),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Category: $_category • Type: $_reportType',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const Divider(height: 24),
          _detail('Generated Date', _dateTime(DateTime.now())),
          _detail('Date Range', '${_date(_startDate)} - ${_date(_endDate)}'),
          _detail('Class', _selectedClass),
          _detail('Section', _selectedSection),
          _detail('Status', _attendanceStatus),
          _detail('Sort', '$_sortBy • $_sortDirection'),
          _detail('Total Records', count.toString()),
          const SizedBox(height: 12),
          if (_category == 'Attendance')
            _attendanceTable(_filteredAttendance)
          else if (_category == 'Students')
            _studentTable(
              _filteredStudents(context.read<StudentProvider>().students),
            )
          else if (_category == 'Teachers')
            ..._filteredTeachers.map(_teacherCard)
          else
            const Text(
              'No connected records are available for this report category '
              'in the local demo version.',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _exportPanel() {
    return _panel(
      child: Column(
        children: [
          _exportRow(
            Icons.table_chart_outlined,
            'CSV',
            'Copy spreadsheet-compatible data',
            'Available',
            Colors.green,
            _copyCsv,
          ),
          const Divider(),
          _exportRow(
            Icons.picture_as_pdf_outlined,
            'PDF',
            'Printable PDF document',
            'Package required',
            Colors.orange,
            () => _showExportNotAvailable('PDF'),
          ),
          const Divider(),
          _exportRow(
            Icons.grid_on_outlined,
            'Excel',
            'Formatted Excel workbook',
            'Package required',
            Colors.orange,
            () => _showExportNotAvailable('Excel'),
          ),
          const Divider(),
          _exportRow(
            Icons.print_outlined,
            'Print',
            'Direct printer output',
            'Package required',
            Colors.orange,
            () => _showExportNotAvailable('Print'),
          ),
          const Divider(),
          _exportRow(
            Icons.preview_outlined,
            'Preview',
            'View the generated report above',
            _reportGenerated ? 'Ready' : 'Not generated',
            _reportGenerated ? Colors.green : Colors.grey,
            () {
              if (!_reportGenerated) {
                _message('Generate a report before previewing.');
              } else {
                _message('Your report preview is displayed above.');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _exportRow(
    IconData icon,
    String title,
    String description,
    String status,
    Color statusColor,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.primary, size: 27),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(description),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _historyCard(_GeneratedReport report) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withOpacity(0.1),
          child: Icon(Icons.description_outlined, color: AppTheme.primary),
        ),
        title: Text(
          report.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${report.category} • ${_dateTime(report.generatedAt)}\n'
          '${report.records} records • Local demo history',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'preview') {
              _showHistoryPreview(report);
            } else if (value == 'delete') {
              _deleteHistory(report);
            } else if (value == 'download') {
              _message('Historical report files are not stored in this demo.');
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'preview', child: Text('View Details')),
            PopupMenuItem(value: 'download', child: Text('Download')),
            PopupMenuItem(value: 'delete', child: Text('Delete History')),
          ],
        ),
        onTap: () => _showHistoryPreview(report),
      ),
    );
  }

  // =========================================================
  // SHARED UI COMPONENTS
  // =========================================================

  Widget _tabIntro(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: _sectionHeading(title, subtitle),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ],
    );
  }

  Widget _filterPanel({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 650 ? 2 : 1;

          if (columns == 1) {
            return Column(
              children: children
                  .map(
                    (child) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: child,
                    ),
                  )
                  .toList(),
            );
          }

          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: children.map((child) {
              return SizedBox(
                width: (constraints.maxWidth - 10) / 2,
                child: child,
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    final safeValue = items.contains(value) ? value : items.first;

    return DropdownButtonFormField<String>(
      value: safeValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }

  Widget _dateRangeTile() {
    return InkWell(
      onTap: _pickDateRange,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.date_range, color: AppTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Date Range',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_date(_startDate)} - ${_date(_endDate)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_calendar_outlined),
          ],
        ),
      ),
    );
  }

  Widget _searchField(String hint) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {
          _currentPage = 0;
        }),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _currentPage = 0);
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: AppTheme.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _sortControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: _dropdown(
              label: 'Sort By',
              value: _sortBy,
              items: const ['Name', 'Class', 'Student ID'],
              onChanged: (value) => setState(() {
                _sortBy = value;
              }),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _dropdown(
              label: 'Direction',
              value: _sortDirection,
              items: const ['Ascending', 'Descending'],
              onChanged: (value) => setState(() {
                _sortDirection = value;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          const Spacer(),
          TextButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.filter_alt_off, size: 18),
            label: const Text('Clear Filters'),
          ),
          TextButton.icon(
            onPressed: _copyCsv,
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy CSV'),
          ),
        ],
      ),
    );
  }

  Widget _pagination(int total) {
    final pages = (total / _pageSize).ceil();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$total records',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        Row(
          children: [
            const Text('Rows: ', style: TextStyle(fontSize: 12)),
            DropdownButton<int>(
              value: _pageSize,
              underline: const SizedBox(),
              items: const [10, 25, 50].map((size) {
                return DropdownMenuItem(
                  value: size,
                  child: Text(size.toString()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _pageSize = value;
                    _currentPage = 0;
                  });
                }
              },
            ),
            IconButton(
              onPressed: _currentPage > 0
                  ? () => setState(() => _currentPage--)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('${pages == 0 ? 0 : _currentPage + 1}/$pages'),
            IconButton(
              onPressed: _currentPage + 1 < pages
                  ? () => setState(() => _currentPage++)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _miniStat(
    String title,
    String value, {
    Color color = AppTheme.primary,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _chartCard({
    required String title,
    required String subtitle,
    required Map<String, double> values,
  }) {
    final maxValue = values.values.fold<double>(
      1,
      (maximum, value) => value > maximum ? value : maximum,
    );

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 16),
          ...values.entries.map((entry) {
            final ratio = (entry.value / maxValue).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                children: [
                  SizedBox(
                    width: 75,
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 10,
                        backgroundColor: AppTheme.border,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 45,
                    child: Text(
                      entry.value % 1 == 0
                          ? entry.value.toInt().toString()
                          : entry.value.toStringAsFixed(1),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: child,
    );
  }

  Widget _quickAction(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withOpacity(0.1),
          child: Icon(icon, color: AppTheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _countLabel(String label, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text('$label: $count', style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _infoLine(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String title, String description, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _demoNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.withOpacity(0.25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.orange, size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'LOCAL DEMO MODE: Student and class lists use current '
              'StudentProvider data. Teacher records and attendance '
              'report rows are sample data. These are not official '
              'database reports. Gender, admission, leave and historical '
              'records are not available in the current models.',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
