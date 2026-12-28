import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../attendance_records_screen.dart';
import '../viewTimetable/teacher_view_timetable_screen.dart';

const Color _primaryColor = Color(0xFF002366);
const Color _backgroundColor = Color(0xFFF5F7FB);
const Color _successColor = Color(0xFF16834A);
const Color _mutedColor = Color(0xFF64748B);

class TeacherMySubjectsScreen extends StatefulWidget {
  const TeacherMySubjectsScreen({super.key});

  @override
  State<TeacherMySubjectsScreen> createState() =>
      _TeacherMySubjectsScreenState();
}

class _TeacherMySubjectsScreenState extends State<TeacherMySubjectsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;

  List<_TeacherSubject> _subjects = [];

  String _selectedYear = 'All';
  String _selectedSection = 'All';
  String _sortOrder = 'A-Z';

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Your session has expired. Please log in again.');
      }

      // Find the active teacher record linked to the logged-in user.
      final teacherResponse = await _supabase
          .from('teachers')
          .select('id')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .maybeSingle();

      if (teacherResponse == null) {
        throw Exception('No active teacher record was found for this account.');
      }

      final teacherId = teacherResponse['id'].toString();

      // Load only subjects assigned to this teacher.
      final subjectResponse = await _supabase
          .from('subjects')
          .select('id, subject_name, teacher_id')
          .eq('teacher_id', teacherId)
          .order('subject_name');

      final loadedSubjects = <_TeacherSubject>[];

      for (final subjectRow in subjectResponse) {
        final subjectId = subjectRow['id'].toString();

        // Load the class IDs assigned to this subject.
        final classSubjectResponse = await _supabase
            .from('class_subjects')
            .select('class_id')
            .eq('subject_id', subjectId);

        final classIds = classSubjectResponse
            .map((row) => row['class_id'].toString())
            .toSet()
            .toList();

        List<_AssignedClass> assignedClasses = [];

        if (classIds.isNotEmpty) {
          // RLS allows the subject teacher to view classes they teach.
          final classResponse = await _supabase
              .from('classes')
              .select('id, class_name, section, academic_year')
              .inFilter('id', classIds)
              .order('class_name');

          for (final classRow in classResponse) {
            final classId = classRow['id'].toString();

            // Use the secured RPC instead of querying student records
            // directly. The RPC validates subject-teacher access.
            final rosterResponse = await _supabase.rpc(
              'get_subject_class_roster',
              params: {'_class_id': classId},
            );

            final roster = (rosterResponse as List)
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList();

            assignedClasses.add(
              _AssignedClass(
                id: classId,
                name: classRow['class_name']?.toString() ?? 'Unknown class',
                section: classRow['section']?.toString() ?? '',
                academicYear:
                    classRow['academic_year']?.toString() ?? 'Not specified',
                students: roster
                    .map(
                      (student) => _SubjectStudent(
                        rollNumber:
                            student['out_roll_number']?.toString() ?? '',
                        name:
                            student['out_student_name']?.toString() ??
                            'Unknown student',
                        className: student['out_class_name']?.toString() ?? '',
                        section: student['out_section']?.toString() ?? '',
                      ),
                    )
                    .toList(),
              ),
            );
          }
        }

        // Load the timetable entries assigned to this subject.
        final timetableResponse = await _supabase
            .from('timetable')
            .select(
              'id, class_id, day_of_week, period_number, start_time, end_time',
            )
            .eq('subject_id', subjectId)
            .order('day_of_week')
            .order('period_number');

        final timetable = timetableResponse
            .map(
              (row) => _SubjectPeriod(
                id: row['id'].toString(),
                classId: row['class_id'].toString(),
                day: (row['day_of_week'] as num).toInt(),
                period: (row['period_number'] as num).toInt(),
                startTime: row['start_time']?.toString() ?? '',
                endTime: row['end_time']?.toString() ?? '',
              ),
            )
            .toList();

        loadedSubjects.add(
          _TeacherSubject(
            id: subjectId,
            name: subjectRow['subject_name']?.toString() ?? 'Unnamed subject',
            classes: assignedClasses,
            timetable: timetable,
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _subjects = loadedSubjects;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _friendlyError(error);
      });
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();

    if (message.contains('get_subject_class_roster')) {
      return 'Unable to load the student roster. Please check the roster RPC permissions.';
    }

    if (message.contains('permission denied') || message.contains('RLS')) {
      return 'Access was denied by the database security policies. Please check the teacher account permissions.';
    }

    return message.replaceFirst('Exception: ', '');
  }

  List<String> get _academicYears {
    final years =
        _subjects
            .expand((subject) => subject.classes)
            .map((item) => item.academicYear)
            .where((year) => year.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return ['All', ...years];
  }

  List<String> get _sections {
    final sections =
        _subjects
            .expand((subject) => subject.classes)
            .map((item) => item.section)
            .where((section) => section.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return ['All', ...sections];
  }

  List<_TeacherSubject> get _filteredSubjects {
    final query = _searchController.text.trim().toLowerCase();

    final result = _subjects.where((subject) {
      final matchesSearch =
          query.isEmpty ||
          subject.name.toLowerCase().contains(query) ||
          subject.classes.any(
            (item) =>
                item.name.toLowerCase().contains(query) ||
                item.section.toLowerCase().contains(query),
          );

      final matchesYear =
          _selectedYear == 'All' ||
          subject.classes.any((item) => item.academicYear == _selectedYear);

      final matchesSection =
          _selectedSection == 'All' ||
          subject.classes.any((item) => item.section == _selectedSection);

      return matchesSearch && matchesYear && matchesSection;
    }).toList();

    if (_sortOrder == 'Z-A') {
      result.sort((a, b) => b.name.compareTo(a.name));
    } else {
      result.sort((a, b) => a.name.compareTo(b.name));
    }

    return result;
  }

  int get _totalClasses => _subjects
      .expand((subject) => subject.classes)
      .map((item) => item.id)
      .toSet()
      .length;

  int get _totalStudents => _subjects.fold(
    0,
    (total, subject) =>
        total +
        subject.classes.fold(
          0,
          (classTotal, item) => classTotal + item.students.length,
        ),
  );

  int get _weeklyPeriods =>
      _subjects.fold(0, (total, subject) => total + subject.timetable.length);

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedYear = 'All';
      _selectedSection = 'All';
      _sortOrder = 'A-Z';
    });
  }

  void _openSubject(_TeacherSubject subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SubjectDetailsScreen(subject: subject),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'My Subjects',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh subjects',
            onPressed: _isLoading ? null : _loadSubjects,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _ErrorView(message: _errorMessage!, onRetry: _loadSubjects);
    }

    if (_subjects.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadSubjects,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 130),
            _EmptyView(
              icon: Icons.menu_book_outlined,
              title: 'No subjects assigned',
              message: 'Your assigned subjects will appear here when the administrator allocates them.',
            ),
          ],
        ),
      );
    }

    final filtered = _filteredSubjects;

    return RefreshIndicator(
      onRefresh: _loadSubjects,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _buildWelcomeHeader(),
          const SizedBox(height: 16),
          _buildOverview(),
          const SizedBox(height: 22),
          _buildSearchAndFilters(),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Assigned Subjects',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _primaryColor,
                ),
              ),
              Text(
                '${filtered.length} found',
                style: const TextStyle(color: _mutedColor, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const _EmptyView(
              icon: Icons.search_off,
              title: 'No matching subjects',
              message: 'Try changing your search or filters.',
            )
          else
            ...filtered.map(
              (subject) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SubjectCard(
                  subject: subject,
                  onTap: () => _openSubject(subject),
                ),
              ),
            ),
          const SizedBox(height: 12),
          _buildQuickLinks(),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'MASS • Teacher Portal',
              style: TextStyle(color: _mutedColor, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _primaryColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white24,
            child: Icon(Icons.menu_book, color: Colors.white, size: 27),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Teaching Subjects',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'View your subject assignments, classes and timetable.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.75,
      children: [
        _SummaryCard(
          title: 'Assigned Subjects',
          value: _subjects.length.toString(),
          icon: Icons.menu_book,
          color: const Color(0xFF3159B7),
        ),
        _SummaryCard(
          title: 'Assigned Classes',
          value: _totalClasses.toString(),
          icon: Icons.school,
          color: const Color(0xFF16834A),
        ),
        _SummaryCard(
          title: 'Total Students',
          value: _totalStudents.toString(),
          icon: Icons.groups,
          color: const Color(0xFF8052B8),
        ),
        _SummaryCard(
          title: 'Weekly Periods',
          value: _weeklyPeriods.toString(),
          icon: Icons.calendar_month,
          color: const Color(0xFFD17A20),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Search & Filters',
            style: TextStyle(fontWeight: FontWeight.w700, color: _primaryColor),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search subject, class or section...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: _backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FilterDropdown(
                  label: 'Academic Year',
                  value: _academicYears.contains(_selectedYear)
                      ? _selectedYear
                      : 'All',
                  items: _academicYears,
                  onChanged: (value) {
                    setState(() => _selectedYear = value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterDropdown(
                  label: 'Section',
                  value: _sections.contains(_selectedSection)
                      ? _selectedSection
                      : 'All',
                  items: _sections,
                  onChanged: (value) {
                    setState(() => _selectedSection = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FilterDropdown(
                  label: 'Sort',
                  value: _sortOrder,
                  items: const ['A-Z', 'Z-A'],
                  onChanged: (value) {
                    setState(() => _sortOrder = value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.restart_alt, size: 17),
                  label: const Text('Reset filters'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLinks() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Navigation',
            style: TextStyle(
              color: _primaryColor,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          _QuickLink(
            icon: Icons.calendar_month,
            title: 'View Timetable',
            subtitle: 'Open your weekly teaching timetable',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TeacherViewTimetableScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),
          _QuickLink(
            icon: Icons.fact_check_outlined,
            title: 'Attendance Records',
            subtitle: 'Open the attendance records module',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AttendanceRecordsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SUBJECT DETAILS
// -----------------------------------------------------------------------------

class _SubjectDetailsScreen extends StatefulWidget {
  final _TeacherSubject subject;

  const _SubjectDetailsScreen({required this.subject});

  @override
  State<_SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<_SubjectDetailsScreen> {
  int _selectedTab = 0;
  String _studentSearch = '';
  String _studentSort = 'Roll Number';

  List<_SubjectStudent> get _allStudents {
    final students = widget.subject.classes
        .expand((item) => item.students)
        .toList();

    if (_studentSort == 'Name') {
      students.sort((a, b) => a.name.compareTo(b.name));
    } else {
      students.sort((a, b) => a.rollNumber.compareTo(b.rollNumber));
    }

    return students.where((student) {
      final query = _studentSearch.toLowerCase().trim();

      return query.isEmpty ||
          student.name.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query) ||
          student.className.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        title: Text(subject.name),
      ),
      body: Column(
        children: [
          _buildSubjectHeader(),
          _buildTabs(),
          Expanded(child: _buildSelectedTab()),
        ],
      ),
    );
  }

  Widget _buildSubjectHeader() {
    final subject = widget.subject;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EEFF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.menu_book,
                  color: _primaryColor,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        color: _primaryColor,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Assigned subject',
                      style: TextStyle(color: _mutedColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Chip(
                label: Text('Read only'),
                visualDensity: VisualDensity.compact,
                backgroundColor: Color(0xFFE5F5EB),
                labelStyle: TextStyle(
                  color: _successColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MiniMetric(
                label: 'Classes',
                value: subject.classes.length.toString(),
              ),
              _MiniMetric(
                label: 'Students',
                value: subject.classes
                    .fold<int>(0, (total, item) => total + item.students.length)
                    .toString(),
              ),
              _MiniMetric(
                label: 'Periods / week',
                value: subject.timetable.length.toString(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    const tabs = ['Overview', 'Classes', 'Students', 'Timetable'];

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(tabs.length, (index) {
            final selected = _selectedTab == index;

            return InkWell(
              onTap: () => setState(() => _selectedTab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? _primaryColor : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: selected ? _primaryColor : _mutedColor,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSelectedTab() {
    switch (_selectedTab) {
      case 1:
        return _buildClassesTab();
      case 2:
        return _buildStudentsTab();
      case 3:
        return _buildTimetableTab();
      default:
        return _buildOverviewTab();
    }
  }

  Widget _buildOverviewTab() {
    final subject = widget.subject;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionPanel(
          title: 'Subject Information',
          children: [
            _InfoRow(label: 'Subject name', value: subject.name),
            _InfoRow(
              label: 'Assignment status',
              value: 'Assigned',
              valueColor: _successColor,
            ),
            _InfoRow(
              label: 'Assigned classes',
              value: subject.classes.length.toString(),
            ),
            _InfoRow(
              label: 'Weekly periods',
              value: subject.timetable.length.toString(),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionPanel(
          title: 'Assigned Classes',
          children: subject.classes.isEmpty
              ? [
                  const _InlineEmpty(
                    message: 'No classes are currently linked to this subject.',
                  ),
                ]
              : subject.classes.map((item) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8EEFF),
                      child: Icon(Icons.school, color: _primaryColor),
                    ),
                    title: Text(
                      '${item.name}${item.section.isEmpty ? '' : ' - ${item.section}'}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item.academicYear} • ${item.students.length} students',
                    ),
                  );
                }).toList(),
        ),
        const SizedBox(height: 14),
        _SectionPanel(
          title: 'Attendance Overview',
          children: const [
            Icon(Icons.lock_outline, color: _mutedColor, size: 27),
            SizedBox(height: 8),
            Text(
              'Attendance statistics are not available to subject teachers under the current database security policies. The attendance module remains separate.',
              style: TextStyle(color: _mutedColor, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClassesTab() {
    final classes = widget.subject.classes;

    if (classes.isEmpty) {
      return const _InlineEmpty(
        message: 'No classes have been assigned to this subject.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: classes.map((item) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE5EAF2)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.school, color: _primaryColor),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        '${item.name}${item.section.isEmpty ? '' : ' - ${item.section}'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const Icon(Icons.check_circle, color: _successColor),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoRow(label: 'Academic year', value: item.academicYear),
                _InfoRow(
                  label: 'Enrolled students',
                  value: item.students.length.toString(),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStudentsTab() {
    final students = _allStudents;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => _studentSearch = value),
            decoration: InputDecoration(
              hintText: 'Search student name or roll number',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text('Sort by:', style: TextStyle(color: _mutedColor)),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _studentSort,
                items: const [
                  DropdownMenuItem(
                    value: 'Roll Number',
                    child: Text('Roll Number'),
                  ),
                  DropdownMenuItem(value: 'Name', child: Text('Name')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _studentSort = value);
                  }
                },
              ),
              const Spacer(),
              Text(
                '${students.length} students',
                style: const TextStyle(color: _mutedColor, fontSize: 12),
              ),
            ],
          ),
        ),
        Expanded(
          child: students.isEmpty
              ? const _InlineEmpty(
                  message: 'No students found for this subject.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final student = students[index];

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: _panelDecoration(),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE8EEFF),
                            child: Text(
                              student.name.isEmpty
                                  ? '?'
                                  : student.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.w800,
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
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Roll No: ${student.rollNumber}',
                                  style: const TextStyle(
                                    color: _mutedColor,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${student.className} ${student.section}',
                                  style: const TextStyle(
                                    color: _mutedColor,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTimetableTab() {
    final periods = [...widget.subject.timetable]
      ..sort((a, b) {
        final dayCompare = a.day.compareTo(b.day);
        return dayCompare != 0 ? dayCompare : a.period.compareTo(b.period);
      });

    if (periods.isEmpty) {
      return const _InlineEmpty(
        message: 'No timetable periods are currently assigned.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: periods.map((period) {
        final assignedClass = widget.subject.classes
            .where((item) => item.id == period.classId)
            .firstOrNull;

        final classLabel = assignedClass == null
            ? 'Class not available'
            : '${assignedClass.name} ${assignedClass.section}';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: _panelDecoration(),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EEFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'P${period.period}',
                    style: const TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dayName(period.day),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      classLabel,
                      style: const TextStyle(color: _mutedColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatTime(period.startTime),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _formatTime(period.endTime),
                    style: const TextStyle(color: _mutedColor, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// -----------------------------------------------------------------------------
// REUSABLE UI COMPONENTS
// -----------------------------------------------------------------------------

class _SubjectCard extends StatelessWidget {
  final _TeacherSubject subject;
  final VoidCallback onTap;

  const _SubjectCard({required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final studentCount = subject.classes.fold<int>(
      0,
      (total, item) => total + item.students.length,
    );

    final classLabels = subject.classes
        .map(
          (item) =>
              '${item.name}${item.section.isEmpty ? '' : '-${item.section}'}',
        )
        .toList();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5EAF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EEFF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.menu_book, color: _primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      subject.name,
                      style: const TextStyle(
                        color: _primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Chip(
                    label: Text('Assigned'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Color(0xFFE5F5EB),
                    labelStyle: TextStyle(
                      color: _successColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              _InfoRow(
                label: 'Assigned classes',
                value: classLabels.isEmpty ? 'None' : classLabels.join(', '),
              ),
              _InfoRow(label: 'Total students', value: studentCount.toString()),
              _InfoRow(
                label: 'Weekly periods',
                value: subject.timetable.length.toString(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Spacer(),
                  const Text(
                    'View Subject Details',
                    style: TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: _primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: _primaryColor,
                  ),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: _mutedColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: _backgroundColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )
          .toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFE8EEFF),
        child: Icon(icon, color: _primaryColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: _mutedColor),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
    );
  }
}

class _SectionPanel extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionPanel({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _primaryColor,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: _mutedColor, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: _primaryColor,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _mutedColor, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyView({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.blueGrey.shade200),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _mutedColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  final String message;

  const _InlineEmpty({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _mutedColor, fontSize: 12),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load subjects',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DATA MODELS
// -----------------------------------------------------------------------------

class _TeacherSubject {
  final String id;
  final String name;
  final List<_AssignedClass> classes;
  final List<_SubjectPeriod> timetable;

  const _TeacherSubject({
    required this.id,
    required this.name,
    required this.classes,
    required this.timetable,
  });
}

class _AssignedClass {
  final String id;
  final String name;
  final String section;
  final String academicYear;
  final List<_SubjectStudent> students;

  const _AssignedClass({
    required this.id,
    required this.name,
    required this.section,
    required this.academicYear,
    required this.students,
  });
}

class _SubjectStudent {
  final String rollNumber;
  final String name;
  final String className;
  final String section;

  const _SubjectStudent({
    required this.rollNumber,
    required this.name,
    required this.className,
    required this.section,
  });
}

class _SubjectPeriod {
  final String id;
  final String classId;
  final int day;
  final int period;
  final String startTime;
  final String endTime;

  const _SubjectPeriod({
    required this.id,
    required this.classId,
    required this.day,
    required this.period,
    required this.startTime,
    required this.endTime,
  });
}

// -----------------------------------------------------------------------------
// HELPERS
// -----------------------------------------------------------------------------

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0xFFE5EAF2)),
  );
}

String _dayName(int day) {
  const days = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
  };

  return days[day] ?? 'Unknown day';
}

String _formatTime(String value) {
  if (value.isEmpty) return '--:--';

  final parts = value.split(':');
  if (parts.length < 2) return value;

  final hour = int.tryParse(parts[0]);
  final minute = parts[1];

  if (hour == null) return value;

  final suffix = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;

  return '$displayHour:$minute $suffix';
}
