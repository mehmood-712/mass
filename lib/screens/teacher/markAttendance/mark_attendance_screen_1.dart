// MAIN SCREEN: Attendance Navigation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/mock_attendance_data.dart';
import '../../../features/student/student_provider.dart';
import '../../../features/attendance/attendance_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

import 'mark_attendance_screen_2.dart';
import 'mark_attendance_screen_3.dart';
import 'mark_attendance_screen_4.dart';
import 'mark_attendance_screen_5.dart';
import 'mark_attendance_screen_6.dart';
import 'mark_attendance_screen_7.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();

  final Map<String, String> _attendance = {};
  final Map<String, String> _savedAttendance = {};
  final Map<String, String> _remarks = {};

  static const List<String> _attendanceStatuses = [
    'Present',
    'Absent',
    'Late',
    'Leave',
  ];

  static const List<String> _subjects = [
    'Mathematics',
    'English',
    'Urdu',
    'Science',
    'Computer Science',
    'Islamiat',
  ];

  static const List<String> _periods = [
    'Period 1',
    'Period 2',
    'Period 3',
    'Period 4',
    'Period 5',
    'Period 6',
    'Period 7',
    'Period 8',
  ];

  DateTime _selectedDate = DateTime.now();

  String? _selectedClassName;
  String? _selectedSection;
  String? _selectedSubject;
  String? _selectedPeriod;

  String _statusFilter = 'All';
  String _sortBy = 'Roll Number';

  bool _sortAscending = true;
  bool _isConfirmed = false;
  bool _isEditingSaved = false;
  bool _hasExistingRecords = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    final classes = context.read<StudentProvider>().classes;

    if (classes.isNotEmpty) {
      _selectedClassName = classes.first.name;
      _selectedSection = classes.first.section;
    }

    _selectedSubject = _subjects.first;
    _selectedPeriod = _periods.first;

    _loadExistingAttendance();
  }

  @override
  void dispose() {
    if (mounted) {
      _searchController.dispose();
    }
    super.dispose();
  }

  List<MassClass> get _availableClasses {
    return context.read<StudentProvider>().classes;
  }

  List<String> get _classNames {
    return _availableClasses.map((item) => item.name).toSet().toList()..sort();
  }

  List<String> get _sections {
    if (_selectedClassName == null) return [];

    return _availableClasses
        .where((item) => item.name == _selectedClassName)
        .map((item) => item.section)
        .toSet()
        .toList()
      ..sort();
  }

  List<MassStudent> get _classStudents {
    if (_selectedClassName == null || _selectedSection == null) {
      return [];
    }

    return context.read<StudentProvider>().students.where((student) {
      return student.className == _selectedClassName &&
          student.section == _selectedSection;
    }).toList();
  }

  List<MassStudent> get _filteredStudents {
    final query = _searchController.text.trim().toLowerCase();

    List<MassStudent> result = _classStudents.where((student) {
      final matchesSearch =
          query.isEmpty ||
          student.name.toLowerCase().contains(query) ||
          student.studentId.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query);

      final status = _attendance[student.studentId] ?? 'Unmarked';

      final matchesStatus = _statusFilter == 'All' || status == _statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();

    result.sort((a, b) {
      int comparison;

      if (_sortBy == 'Name') {
        comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      } else {
        comparison = a.rollNumber.compareTo(b.rollNumber);
      }

      return _sortAscending ? comparison : -comparison;
    });

    return result;
  }

  int get _totalStudents => _classStudents.length;

  int get _presentCount => _countStatus('Present');

  int get _absentCount => _countStatus('Absent');

  int get _lateCount => _countStatus('Late');

  int get _leaveCount => _countStatus('Leave');

  int get _unmarkedCount => _countStatus('Unmarked');

  int _countStatus(String status) {
    return _classStudents.where((student) {
      return (_attendance[student.studentId] ?? 'Unmarked') == status;
    }).length;
  }

  double get _attendancePercentage {
    if (_totalStudents == 0) return 0;

    return ((_presentCount + _lateCount) / _totalStudents) * 100;
  }

  bool get _isLocked => _isConfirmed && !_isEditingSaved;

  bool get _allMarked => _totalStudents > 0 && _unmarkedCount == 0;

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

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  void _loadExistingAttendance() {
    final students = _classStudents;

    if (students.isEmpty) {
      _attendance.clear();
      _savedAttendance.clear();
      _remarks.clear();
      _hasExistingRecords = false;
      return; // Exit if no students are available
    }

    final provider = context.read<AttendanceProvider>();

    for (final student in students) {
      final records = provider.getRecordsByStudent(student.studentId).where((
        record,
      ) {
        return _isSameDate(record.date, _selectedDate) &&
            record.className == student.className;
      }).toList();

      if (records.isNotEmpty) {
        _attendance[student.studentId] = records.last.status;
        _savedAttendance[student.studentId] = records.last.status;
        _hasExistingRecords = true;
      }
    }

    _isConfirmed =
        students.isNotEmpty &&
        students.every(
          (student) => _savedAttendance.containsKey(student.studentId),
        );

    _isEditingSaved = false;
  }

  void _changeClass(String? value) {
    if (value == null || _isLocked) return;

    setState(() {
      _selectedClassName = value;

      final matchingClasses = _availableClasses
          .where((item) => item.name == value)
          .toList();

      _selectedSection = matchingClasses.isNotEmpty
          ? matchingClasses.first.section
          : null;

      _searchController.clear();
      _statusFilter = 'All';

      _loadExistingAttendance();
    });
  }

  void _changeSection(String? value) {
    if (value == null || _isLocked) return;

    setState(() {
      _selectedSection = value;
      _searchController.clear();
      _statusFilter = 'All';
      _loadExistingAttendance();
    });
  }

  void _changeSubject(String? value) {
    if (value == null || _isLocked) return;

    setState(() {
      _selectedSubject = value;
    });
  }

  void _changePeriod(String? value) {
    if (value == null || _isLocked) return;

    setState(() {
      _selectedPeriod = value;
    });
  }

  Future<void> _selectDate() async {
    if (_isLocked) return;

    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select Attendance Date',
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(selected.year, selected.month, selected.day);

      _loadExistingAttendance();
    });
  }

  void _updateStatus(String studentId, String status) {
    if (_isLocked) return;

    setState(() {
      _attendance[studentId] = status;
    });
  }

  void _markAll(String status) {
    if (_isLocked || _classStudents.isEmpty) return;

    setState(() {
      for (final student in _classStudents) {
        _attendance[student.studentId] = status;
      }
    });
  }

  void _resetAttendance() {
    if (_isLocked) return;

    setState(() {
      _attendance.clear();
      _remarks.clear();
    });
  }

  void _discardChanges() {
    setState(() {
      _attendance
        ..clear()
        ..addAll(_savedAttendance);

      _isEditingSaved = false;
      _isConfirmed = _savedAttendance.length == _totalStudents;
    });
  }

  void _enableEditing() {
    setState(() {
      _isEditingSaved = true;
      _isConfirmed = false;
    });
  }

  Future<bool> _showPreviewDialog() {
    return showAttendancePreviewDialog(
      context: context,
      className: _selectedClassName ?? '-',
      section: _selectedSection ?? '-',
      subject: _selectedSubject ?? '-',
      period: _selectedPeriod ?? '-',
      date: _formatDate(_selectedDate),
      totalStudents: _totalStudents,
      presentCount: _presentCount,
      absentCount: _absentCount,
      lateCount: _lateCount,
      leaveCount: _leaveCount,
      unmarkedCount: _unmarkedCount,
      attendancePercentage: _attendancePercentage,
      allMarked: _allMarked,
    );
  }

  Future<void> _confirmAttendance() async {
    if (_selectedClassName == null ||
        _selectedSection == null ||
        _selectedSubject == null ||
        _selectedPeriod == null) {
      _showMessage('Please complete all attendance setup fields.');
      return;
    }

    if (_classStudents.isEmpty) {
      _showMessage('No students found in this class.');
      return;
    }

    if (!_allMarked) {
      _showMessage(
        'Please mark attendance for all students. '
        '$_unmarkedCount students are still unmarked.',
      );
      return;
    }

    final confirmed = await _showPreviewDialog();

    if (!confirmed || !mounted) return;

    final saveConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Attendance'),
          content: Text(
            'Save attendance for $_totalStudents students '
            'in $_selectedClassName - $_selectedSection '
            'on ${_formatDate(_selectedDate)}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirm & Save'),
            ),
          ],
        );
      },
    );

    if (saveConfirmed != true || !mounted) return;

    await _saveAttendance();
  }

  Future<void> _saveAttendance() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<AttendanceProvider>();
      final now = DateTime.now();
      final time = _formatTime(now);

      for (final student in _classStudents) {
        final status = _attendance[student.studentId]!;

        final existingRecords = provider
            .getRecordsByStudent(student.studentId)
            .where((record) {
              return _isSameDate(record.date, _selectedDate);
            })
            .toList();

        if (existingRecords.any(
          (record) => record.className != student.className,
        )) {
          throw Exception(
            'An attendance record already exists for '
            '${student.name} on this date in another class.',
          );
        }

        if (existingRecords.isNotEmpty) {
          provider.updateAttendanceStatus(
            studentId: student.studentId,
            date: _selectedDate,
            newStatus: status,
            newTime: status == 'Present' || status == 'Late' ? time : '--',
          );
        } else {
          provider.addAttendanceRecord(
            MassAttendanceRecord(
              studentId: student.studentId,
              studentName: student.name,
              rollNumber: student.rollNumber,
              className: student.className,
              date: _selectedDate,
              status: status,
              time: status == 'Present' || status == 'Late' ? time : '--',
            ),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        _savedAttendance
          ..clear()
          ..addAll(_attendance);

        _isConfirmed = true;
        _isEditingSaved = false;
        _hasExistingRecords = true;
        _isLoading = false;
      });

      _showMessage('Attendance saved successfully.');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Unable to save attendance: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _showStudentDetails(MassStudent student, String status) {
    showStudentDetailsDialog(
      context: context,
      student: student,
      status: status,
    );
  }

  void _showHelpDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Attendance Help'),
        content: const Text(
          'CLASS ATTENDANCE\n'
          '1. Select class and section.\n'
          '2. Select subject, date and period.\n'
          '3. Load and mark students.\n'
          '4. Preview and save attendance.\n\n'
          'MY ATTENDANCE\n'
          '1. Check in when you arrive.\n'
          '2. Check out when you leave.\n'
          '3. View your timings and completed history.',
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

  Widget _buildAttendanceInformation() {
    if (!_hasExistingRecords && !_isConfirmed) {
      return const SizedBox(
        height: 0,
      ); // Return a zero-height widget instead of shrink
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.presentLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, color: AppTheme.present),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isConfirmed
                      ? 'Attendance has been saved'
                      : 'Existing attendance records found',
                  style: const TextStyle(
                    color: AppTheme.present,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Date: ${_formatDate(_selectedDate)}',
            style: const TextStyle(color: AppTheme.present, fontSize: 12),
          ),
          Text(
            'Teacher: ${MockAttendanceData.teacherName}',
            style: const TextStyle(color: AppTheme.present, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final classes = studentProvider.classes;
    final students = _filteredStudents;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Mark Attendance'),
          actions: [
            IconButton(
              tooltip: 'Help',
              onPressed: _showHelpDialog,
              icon: const Icon(Icons.help_outline_rounded),
            ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.primary,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            tabs: [
              Tab(icon: Icon(Icons.groups_rounded), text: 'Class Attendance'),
              Tab(icon: Icon(Icons.person_rounded), text: 'My Attendance'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SafeArea(
              child: classes.isEmpty
                  ? const EmptyState(
                      title: 'No Classes Available',
                      message: 'No classes are currently available.',
                      icon: Icons.class_outlined,
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SectionHeader(
                                  title: 'Class Attendance',
                                  subtitle: 'Select a class and mark student attendance',
                                ),
                                const SizedBox(height: 20),
                                AttendanceSetupCard(
                                  classNames: _classNames,
                                  sections: _sections,
                                  subjects: _subjects,
                                  periods: _periods,
                                  selectedClassName: _selectedClassName,
                                  selectedSection: _selectedSection,
                                  selectedSubject: _selectedSubject,
                                  selectedPeriod: _selectedPeriod,
                                  selectedDate: _formatDate(_selectedDate),
                                  teacherName: MockAttendanceData.teacherName,
                                  totalStudents: _totalStudents,
                                  isLocked: _isLocked,
                                  onClassChanged: _changeClass,
                                  onSectionChanged: _changeSection,
                                  onSubjectChanged: _changeSubject,
                                  onPeriodChanged: _changePeriod,
                                  onSelectDate: _selectDate,
                                  onLoadStudents: () {
                                    setState(() {
                                      _loadExistingAttendance();
                                    });
                                    _showMessage(
                                      'Student list loaded successfully.',
                                    );
                                  },
                                ),
                                const SizedBox(height: 24),
                                const SectionHeader(
                                  title: 'Attendance Summary',
                                  subtitle: 'Live attendance status',
                                ),
                                const SizedBox(height: 12),
                                AttendanceSummary(
                                  totalStudents: _totalStudents,
                                  presentCount: _presentCount,
                                  absentCount: _absentCount,
                                  lateCount: _lateCount,
                                  leaveCount: _leaveCount,
                                  unmarkedCount: _unmarkedCount,
                                  attendancePercentage: _attendancePercentage,
                                ),
                                const SizedBox(height: 24),
                                SectionHeader(
                                  title: 'Student List',
                                  subtitle: '$_totalStudents enrolled students',
                                  trailing: StatusChip(
                                    status: _isConfirmed
                                        ? 'Confirmed'
                                        : _hasExistingRecords
                                        ? 'Existing Records'
                                        : 'Pending',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                StudentAttendanceList(
                                  students: students,
                                  totalStudents: _totalStudents,
                                  attendance: _attendance,
                                  remarks: _remarks,
                                  searchController: _searchController,
                                  attendanceStatuses: _attendanceStatuses,
                                  statusFilter: _statusFilter,
                                  sortBy: _sortBy,
                                  sortAscending: _sortAscending,
                                  isLocked: _isLocked,
                                  onSearchChanged: (_) {
                                    setState(() {});
                                  },
                                  onClearSearch: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  onStatusFilterChanged: (value) {
                                    setState(() {
                                      _statusFilter = value;
                                    });
                                  },
                                  onSortChanged: (value) {
                                    setState(() {
                                      _sortBy = value;
                                    });
                                  },
                                  onSortDirectionChanged: () {
                                    setState(() {
                                      _sortAscending = !_sortAscending;
                                    });
                                  },
                                  onMarkAll: _markAll,
                                  onReset: _resetAttendance,
                                  onStatusChanged: _updateStatus,
                                  onRemarksChanged: (studentId, value) {
                                    _remarks[studentId] = value;
                                  },
                                  onShowStudentDetails: _showStudentDetails,
                                ),
                                const SizedBox(height: 16),
                                _buildAttendanceInformation(),
                              ],
                            ),
                          ),
                        ),
                        AttendanceBottomAction(
                          isConfirmed: _isConfirmed,
                          isEditingSaved: _isEditingSaved,
                          isLoading: _isLoading,
                          onEnableEditing: _enableEditing,
                          onDiscard: _discardChanges,
                          onPreview: _showPreviewDialog,
                          onSave: _confirmAttendance,
                        ),
                      ],
                    ),
            ),
            const MyAttendanceTab(),
          ],
        ),
      ),
    );
  }
}

// Next file connection: File 2 ka MyAttendanceTab isi screen ke doosre TabBar tab mein connect hota hai.
