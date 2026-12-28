import 'package:flutter/material.dart';

import '../manage_students_screen.dart';
import '../attendance_records_screen.dart';
import '../mySubjects/teacher_my_subjects_screen.dart';
import '../viewTimetable/teacher_view_timetable_screen.dart';

const Color _primary = Color(0xFF002366);
const Color _secondary = Color(0xFF0A1D56);
const Color _background = Color(0xFFF5F7FB);
const Color _border = Color(0xFFE8ECF2);

// ============================================================
// MAIN SCREEN
// ============================================================

class TeacherMyClassesScreen extends StatefulWidget {
  const TeacherMyClassesScreen({super.key});

  @override
  State<TeacherMyClassesScreen> createState() => _TeacherMyClassesScreenState();
}

class _TeacherMyClassesScreenState extends State<TeacherMyClassesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedSubject = 'All Subjects';
  String _selectedYear = 'All Years';
  String _selectedSection = 'All Sections';

  bool _isLoading = false;
  bool _hasError = false;

  // Temporary UI data.
  // Replace this list with actual assigned-class provider data later.
  final List<TeacherClassData> _classes = demoTeacherClasses;

  List<TeacherClassData> get _filteredClasses {
    final query = _searchController.text.trim().toLowerCase();

    return _classes.where((item) {
      final matchesSearch =
          item.className.toLowerCase().contains(query) ||
          item.classCode.toLowerCase().contains(query) ||
          item.section.toLowerCase().contains(query);

      final matchesSubject =
          _selectedSubject == 'All Subjects' ||
          item.subjects.any((s) => s.name == _selectedSubject);

      final matchesYear =
          _selectedYear == 'All Years' || item.academicYear == _selectedYear;

      final matchesSection =
          _selectedSection == 'All Sections' ||
          item.section == _selectedSection;

      return matchesSearch && matchesSubject && matchesYear && matchesSection;
    }).toList();
  }

  int get _totalStudents =>
      _classes.fold(0, (sum, item) => sum + item.totalStudents);

  int get _totalSubjects {
    final subjects = <String>{};

    for (final item in _classes) {
      for (final subject in item.subjects) {
        subjects.add(subject.name);
      }
    }

    return subjects.length;
  }

  int get _todayPeriods =>
      _classes.fold(0, (sum, item) => sum + item.todayPeriods);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    // TODO: Refresh assigned classes from the actual data provider.
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() => _isLoading = false);
  }

  void _resetFilters() {
    setState(() {
      _selectedSubject = 'All Subjects';
      _selectedYear = 'All Years';
      _selectedSection = 'All Sections';
      _searchController.clear();
    });
  }

  void _openFilters() {
    String subject = _selectedSubject;
    String year = _selectedYear;
    String section = _selectedSection;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final subjects = <String>{
              for (final c in _classes)
                for (final s in c.subjects) s.name,
            }.toList();

            final years = _classes.map((e) => e.academicYear).toSet().toList();

            final sections = _classes.map((e) => e.section).toSet().toList();

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Filter Classes',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: _primary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _FilterDropdown(
                      label: 'Subject',
                      value: subject,
                      options: ['All Subjects', ...subjects],
                      onChanged: (value) {
                        setSheetState(() => subject = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _FilterDropdown(
                      label: 'Academic Year',
                      value: year,
                      options: ['All Years', ...years],
                      onChanged: (value) {
                        setSheetState(() => year = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _FilterDropdown(
                      label: 'Section',
                      value: section,
                      options: ['All Sections', ...sections],
                      onChanged: (value) {
                        setSheetState(() => section = value);
                      },
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _resetFilters();
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedSubject = subject;
                                _selectedYear = year;
                                _selectedSection = section;
                              });
                              Navigator.pop(context);
                            },
                            child: const Text('Apply Filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Classes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: _primary,
          onRefresh: _refresh,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(
          4,
          (_) => Container(
            height: 115,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      );
    }

    if (_hasError) {
      return ListView(
        padding: const EdgeInsets.all(30),
        children: [
          const SizedBox(height: 100),
          const Icon(Icons.cloud_off_outlined, size: 55, color: Colors.grey),
          const SizedBox(height: 15),
          const Text(
            'Unable to load classes',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please check your connection and try again.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 15),
          Center(
            child: ElevatedButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _buildIntro(),
        const SizedBox(height: 20),
        _buildOverview(),
        const SizedBox(height: 22),
        _buildSearch(),
        const SizedBox(height: 12),
        _buildFilterSummary(),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Assigned Classes',
                style: TextStyle(
                  color: _primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${_filteredClasses.length} classes',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_classes.isEmpty)
          const _EmptyState(
            icon: Icons.class_outlined,
            title: 'No classes assigned',
            message: 'Your assigned classes will appear here once the administrator assigns them.',
          )
        else if (_filteredClasses.isEmpty)
          _EmptyState(
            icon: Icons.search_off,
            title: 'No matching classes',
            message: 'Try changing your search or filters.',
            actionLabel: 'Clear Filters',
            onAction: _resetFilters,
          )
        else
          ..._filteredClasses.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: _ClassCard(
                data: item,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TeacherClassDetailsScreen(classData: item),
                    ),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'MASS • Student Attendance Management System',
            style: TextStyle(color: Colors.black38, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_primary, _secondary]),
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Teaching Classes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'View your assigned classes, students, subjects and attendance.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          CircleAvatar(
            radius: 27,
            backgroundColor: Colors.white24,
            child: Icon(Icons.class_outlined, color: Colors.white, size: 29),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    final items = [
      _OverviewData(
        title: 'Total Classes',
        value: '${_classes.length}',
        icon: Icons.class_outlined,
        color: Colors.blue,
      ),
      _OverviewData(
        title: 'Total Students',
        value: '$_totalStudents',
        icon: Icons.people_alt_outlined,
        color: Colors.green,
      ),
      _OverviewData(
        title: 'Subjects',
        value: '$_totalSubjects',
        icon: Icons.menu_book_outlined,
        color: Colors.orange,
      ),
      _OverviewData(
        title: "Today's Periods",
        value: '$_todayPeriods',
        icon: Icons.schedule_outlined,
        color: Colors.purple,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 11,
        mainAxisSpacing: 11,
        childAspectRatio: 1.85,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: item.color.withValues(alpha: 0.10),
                child: Icon(item.icon, color: item.color, size: 21),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.value,
                      style: const TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      item.title,
                      maxLines: 2,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search class, code or section...',
        prefixIcon: const Icon(Icons.search, color: _primary),
        suffixIcon: IconButton(
          tooltip: 'Filters',
          onPressed: _openFilters,
          icon: const Icon(Icons.tune, color: _primary),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _primary),
        ),
      ),
    );
  }

  Widget _buildFilterSummary() {
    final active = [
      if (_selectedSubject != 'All Subjects') _selectedSubject,
      if (_selectedYear != 'All Years') _selectedYear,
      if (_selectedSection != 'All Sections') _selectedSection,
    ];

    if (active.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...active.map(
          (value) => Chip(
            label: Text(value, style: const TextStyle(fontSize: 10)),
            backgroundColor: Colors.blue.shade50,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton(
          onPressed: _resetFilters,
          child: const Text('Clear all', style: TextStyle(fontSize: 11)),
        ),
      ],
    );
  }
}

// ============================================================
// CLASS CARD
// ============================================================

class _ClassCard extends StatelessWidget {
  final TeacherClassData data;
  final VoidCallback onTap;

  const _ClassCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(Icons.class_outlined, color: _primary),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.className,
                          style: const TextStyle(
                            color: _primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${data.classCode} • Section ${data.section}',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(
                    label: data.isAssigned ? 'Assigned' : 'Inactive',
                    color: data.isAssigned ? Colors.green : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  _InfoIconText(
                    icon: Icons.people_outline,
                    text: '${data.totalStudents} Students',
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _InfoIconText(
                      icon: Icons.calendar_today_outlined,
                      text: data.academicYear,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: _border),
              const SizedBox(height: 12),
              const Text(
                'Assigned Subjects',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: data.subjects
                    .map(
                      (subject) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          subject.name,
                          style: const TextStyle(
                            color: _primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    data.isClassTeacher
                        ? Icons.verified_user_outlined
                        : Icons.person_outline,
                    color: data.isClassTeacher ? Colors.green : Colors.black45,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      data.isClassTeacher
                          ? 'You are the Class Teacher'
                          : 'Subject Teacher',
                      style: TextStyle(
                        fontSize: 11,
                        color: data.isClassTeacher
                            ? Colors.green.shade700
                            : Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: _primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 11,
                    color: _primary,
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

// ============================================================
// CLASS DETAILS SCREEN
// ============================================================

class TeacherClassDetailsScreen extends StatelessWidget {
  final TeacherClassData classData;

  const TeacherClassDetailsScreen({super.key, required this.classData});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          title: Text(classData.className),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Students'),
              Tab(text: 'Subjects'),
              Tab(text: 'Timetable'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(data: classData),
            _StudentsTab(data: classData),
            _SubjectsTab(data: classData),
            _TimetableTab(data: classData),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DETAILS: OVERVIEW
// ============================================================

class _OverviewTab extends StatelessWidget {
  final TeacherClassData data;

  const _OverviewTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final attendance = data.attendance;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DetailCard(
          title: 'Class Information',
          child: Column(
            children: [
              _DetailRow('Class', data.className),
              _DetailRow('Class Code', data.classCode),
              _DetailRow('Section', data.section),
              _DetailRow('Academic Year', data.academicYear),
              _DetailRow(
                'Class Teacher',
                data.isClassTeacher ? 'You' : data.classTeacherName,
              ),
              _DetailRow('Total Students', '${data.totalStudents}'),
              _DetailRow(
                'Assignment Status',
                data.isAssigned ? 'Assigned' : 'Inactive',
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _DetailCard(
          title: 'Attendance Overview',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _AttendanceNumber(
                      label: 'Present',
                      value: '${attendance.present}',
                      color: Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _AttendanceNumber(
                      label: 'Absent',
                      value: '${attendance.absent}',
                      color: Colors.red,
                    ),
                  ),
                  Expanded(
                    child: _AttendanceNumber(
                      label: 'Late',
                      value: '${attendance.late}',
                      color: Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _AttendanceNumber(
                      label: 'Leave',
                      value: '${attendance.leave}',
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Present Percentage',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    '${attendance.presentPercentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: attendance.presentPercentage / 100,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation(Colors.green),
                ),
              ),
              const SizedBox(height: 15),
              _DetailRow(
                'Total Attendance Records',
                '${attendance.totalRecords}',
              ),
              _DetailRow('Recent Activity', attendance.recentActivity),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _DetailCard(
          title: 'Quick Actions',
          child: Column(
            children: [
              _NavigationTile(
                icon: Icons.history,
                title: 'Attendance Records',
                subtitle: 'View student attendance history',
                onTap: () => _open(context, const AttendanceRecordsScreen()),
              ),
              _NavigationTile(
                icon: Icons.people_outline,
                title: 'Manage Students',
                subtitle: 'Open student management',
                onTap: () => _open(context, const ManageStudentsScreen()),
              ),
              _NavigationTile(
                icon: Icons.menu_book_outlined,
                title: 'My Subjects',
                subtitle: 'View your assigned subjects',
                onTap: () => _open(context, TeacherMySubjectsScreen()),
              ),
              _NavigationTile(
                icon: Icons.calendar_month_outlined,
                title: 'View Timetable',
                subtitle: 'Open your teaching timetable',
                onTap: () => _open(context, TeacherViewTimetableScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

// ============================================================
// DETAILS: STUDENTS
// ============================================================

class _StudentsTab extends StatefulWidget {
  final TeacherClassData data;

  const _StudentsTab({required this.data});

  @override
  State<_StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<_StudentsTab> {
  final TextEditingController _search = TextEditingController();
  String _sort = 'Roll Number';

  List<TeacherStudentData> get _students {
    final query = _search.text.toLowerCase();

    final result = widget.data.students.where((student) {
      return student.name.toLowerCase().contains(query) ||
          student.studentId.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query);
    }).toList();

    if (_sort == 'Name') {
      result.sort((a, b) => a.name.compareTo(b.name));
    } else {
      result.sort((a, b) => a.rollNumber.compareTo(b.rollNumber));
    }

    return result;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search students...',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Sort students',
                onSelected: (value) {
                  setState(() => _sort = value);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'Roll Number',
                    child: Text('Roll Number'),
                  ),
                  PopupMenuItem(value: 'Name', child: Text('Name')),
                ],
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: _border),
                  ),
                  child: const Icon(Icons.sort, color: _primary),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_students.length} students',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ),
              Text(
                'Sort: $_sort',
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _students.isEmpty
              ? const _EmptyState(
                  icon: Icons.person_search_outlined,
                  title: 'No students found',
                  message: 'Try another search term.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                  itemBuilder: (context, index) {
                    final student = _students[index];

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.shade50,
                            child: const Icon(
                              Icons.person_outline,
                              color: _primary,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${student.studentId} • Roll ${student.rollNumber}',
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 13,
                            color: Colors.black38,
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
}

// ============================================================
// DETAILS: SUBJECTS
// ============================================================

class _SubjectsTab extends StatelessWidget {
  final TeacherClassData data;

  const _SubjectsTab({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.subjects.isEmpty) {
      return const _EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'No subjects assigned',
        message: 'Assigned subjects will appear here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${data.subjects.length} assigned subjects',
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
        const SizedBox(height: 12),
        ...data.subjects.map(
          (subject) => Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.teal.shade50,
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: Colors.teal,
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
                          color: _primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Subject Teacher: ${subject.teacherName}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: Colors.green, size: 19),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// DETAILS: TIMETABLE
// ============================================================

class _TimetableTab extends StatelessWidget {
  final TeacherClassData data;

  const _TimetableTab({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.timetable.isEmpty) {
      return const _EmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'No timetable available',
        message: 'Class timetable entries will appear here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Class Weekly Timetable',
          style: TextStyle(
            fontSize: 16,
            color: _primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...data.timetable.map(
          (period) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                Container(
                  width: 55,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'P${period.period}',
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        period.day,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.subject,
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${period.startTime} - ${period.endTime}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.schedule_outlined,
                  color: Colors.indigo,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// REUSABLE UI COMPONENTS
// ============================================================

class _DetailCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _DetailCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _primary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 11),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _primary,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceNumber extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AttendanceNumber({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
      ],
    );
  }
}

class _NavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavigationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade50,
        child: Icon(icon, color: _primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 10)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 13,
        color: Colors.black45,
      ),
      onTap: onTap,
    );
  }
}

class _InfoIconText extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoIconText({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.black45, size: 15),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54, fontSize: 10),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 9,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: _primary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
          ),
          items: options
              .map(
                (option) => DropdownMenuItem(
                  value: option,
                  child: Text(
                    option,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }
}

// ============================================================
// DATA MODELS
// ============================================================

class TeacherClassData {
  final String classId;
  final String className;
  final String classCode;
  final String section;
  final String academicYear;
  final String classTeacherName;
  final bool isClassTeacher;
  final bool isAssigned;
  final int totalStudents;
  final int todayPeriods;
  final List<TeacherSubjectData> subjects;
  final List<TeacherStudentData> students;
  final List<TeacherPeriodData> timetable;
  final ClassAttendanceSummary attendance;

  const TeacherClassData({
    required this.classId,
    required this.className,
    required this.classCode,
    required this.section,
    required this.academicYear,
    required this.classTeacherName,
    required this.isClassTeacher,
    required this.isAssigned,
    required this.totalStudents,
    required this.todayPeriods,
    required this.subjects,
    required this.students,
    required this.timetable,
    required this.attendance,
  });
}

class TeacherSubjectData {
  final String name;
  final String teacherName;

  const TeacherSubjectData({required this.name, required this.teacherName});
}

class TeacherStudentData {
  final String name;
  final String studentId;
  final String rollNumber;

  const TeacherStudentData({
    required this.name,
    required this.studentId,
    required this.rollNumber,
  });
}

class TeacherPeriodData {
  final String day;
  final int period;
  final String subject;
  final String startTime;
  final String endTime;

  const TeacherPeriodData({
    required this.day,
    required this.period,
    required this.subject,
    required this.startTime,
    required this.endTime,
  });
}

class ClassAttendanceSummary {
  final int present;
  final int absent;
  final int late;
  final int leave;
  final int totalRecords;
  final String recentActivity;

  const ClassAttendanceSummary({
    required this.present,
    required this.absent,
    required this.late,
    required this.leave,
    required this.totalRecords,
    required this.recentActivity,
  });

  int get total => present + absent + late + leave;

  double get presentPercentage => total == 0 ? 0 : (present / total) * 100;
}

class _OverviewData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _OverviewData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

// ============================================================
// TEMPORARY DEMO DATA
// Replace with real database/provider data before production.
// ============================================================

const List<TeacherClassData> demoTeacherClasses = [
  TeacherClassData(
    classId: 'demo-class-01',
    className: 'Class 01',
    classCode: '01',
    section: 'A',
    academicYear: '2026-2027',
    classTeacherName: 'Muhammad Hamza',
    isClassTeacher: true,
    isAssigned: true,
    totalStudents: 30,
    todayPeriods: 3,
    subjects: [
      TeacherSubjectData(name: 'English', teacherName: 'Muhammad Hamza'),
      TeacherSubjectData(name: 'Mathematics', teacherName: 'Usman Ghani'),
    ],
    students: [
      TeacherStudentData(
        name: 'Hamza Yousaf',
        studentId: 'MASS-01-01-2025-001',
        rollNumber: '001',
      ),
      TeacherStudentData(
        name: 'Aiman Siddiqui',
        studentId: 'MASS-01-01-2025-002',
        rollNumber: '002',
      ),
      TeacherStudentData(
        name: 'Abdullah Qureshi',
        studentId: 'MASS-01-01-2025-003',
        rollNumber: '003',
      ),
    ],
    timetable: [
      TeacherPeriodData(
        day: 'Mon',
        period: 1,
        subject: 'English',
        startTime: '08:00 AM',
        endTime: '08:40 AM',
      ),
      TeacherPeriodData(
        day: 'Mon',
        period: 2,
        subject: 'Mathematics',
        startTime: '08:40 AM',
        endTime: '09:20 AM',
      ),
      TeacherPeriodData(
        day: 'Tue',
        period: 1,
        subject: 'English',
        startTime: '08:00 AM',
        endTime: '08:40 AM',
      ),
    ],
    attendance: ClassAttendanceSummary(
      present: 24,
      absent: 3,
      late: 2,
      leave: 1,
      totalRecords: 30,
      recentActivity: 'Latest attendance: Today',
    ),
  ),
  TeacherClassData(
    classId: 'demo-class-02',
    className: 'Class 02',
    classCode: '02',
    section: 'A',
    academicYear: '2026-2027',
    classTeacherName: 'Ayesha Siddiqua',
    isClassTeacher: false,
    isAssigned: true,
    totalStudents: 30,
    todayPeriods: 2,
    subjects: [
      TeacherSubjectData(name: 'Urdu', teacherName: 'Ayesha Siddiqua'),
      TeacherSubjectData(name: 'Science', teacherName: 'Fatima Zahra'),
    ],
    students: [
      TeacherStudentData(
        name: 'Ali Ahmed',
        studentId: 'MASS-02-01-2025-001',
        rollNumber: '001',
      ),
      TeacherStudentData(
        name: 'Sara Khan',
        studentId: 'MASS-02-01-2025-002',
        rollNumber: '002',
      ),
    ],
    timetable: [
      TeacherPeriodData(
        day: 'Wed',
        period: 1,
        subject: 'Urdu',
        startTime: '08:00 AM',
        endTime: '08:40 AM',
      ),
    ],
    attendance: ClassAttendanceSummary(
      present: 26,
      absent: 2,
      late: 1,
      leave: 1,
      totalRecords: 30,
      recentActivity: 'Latest attendance: Today',
    ),
  ),
];
