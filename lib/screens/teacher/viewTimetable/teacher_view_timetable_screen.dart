import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
// TEACHER VIEW TIMETABLE SCREEN
// Daily + Weekly + List Views
// Supabase Connected | Read Only
// ============================================================

class TeacherViewTimetableScreen extends StatefulWidget {
  const TeacherViewTimetableScreen({super.key});

  @override
  State<TeacherViewTimetableScreen> createState() =>
      _TeacherViewTimetableScreenState();
}

enum _TimetableView { daily, weekly, list }

class _TeacherViewTimetableScreenState
    extends State<TeacherViewTimetableScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  static const Color _primary = Color(0xFF002366);
  static const Color _secondary = Color(0xFF0A1D56);

  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  bool _isLoading = true;
  String? _errorMessage;

  _TimetableView _selectedView = _TimetableView.daily;

  int _selectedDay = DateTime.now().weekday.clamp(1, 6).toInt() - 1;

  String? _selectedClassId;
  String? _selectedSubjectId;

  List<_TimetablePeriod> _allPeriods = [];

  @override
  void initState() {
    super.initState();
    _loadTimetable();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // 1. LOAD TEACHER TIMETABLE FROM SUPABASE
  // ============================================================

  Future<void> _loadTimetable() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login again to view your timetable.');
      }

      // Find logged-in teacher.
      final teacher = await _supabase
          .from('teachers')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (teacher == null) {
        throw Exception('Teacher profile was not found.');
      }

      final String teacherId = teacher['id'].toString();

      // Find subjects assigned to this teacher.
      final subjectRows = await _supabase
          .from('subjects')
          .select('id, subject_name')
          .eq('teacher_id', teacherId);

      final Map<String, String> subjectNames = {};

      for (final row in subjectRows) {
        subjectNames[row['id'].toString()] =
            row['subject_name']?.toString() ?? 'Unknown Subject';
      }

      final subjectIds = subjectNames.keys.toList();

      // Find classes where this teacher is the class teacher.
      final classTeacherRows = await _supabase
          .from('classes')
          .select('id, name, section, academic_year')
          .eq('teacher_id', teacherId);

      final Map<String, _TimetableClass> classDetails = {};

      for (final row in classTeacherRows) {
        final id = row['id'].toString();

        classDetails[id] = _TimetableClass(
          id: id,
          name: row['name']?.toString() ?? 'Unknown Class',
          section: row['section']?.toString() ?? '',
          academicYear: row['academic_year']?.toString() ?? '',
        );
      }

      // Find additional classes assigned through subjects.
      if (subjectIds.isNotEmpty) {
        final classSubjectRows = await _supabase
            .from('class_subjects')
            .select('class_id')
            .inFilter('subject_id', subjectIds);

        final additionalClassIds = classSubjectRows
            .map((row) => row['class_id'].toString())
            .toSet()
            .toList();

        if (additionalClassIds.isNotEmpty) {
          final additionalClasses = await _supabase
              .from('classes')
              .select('id, name, section, academic_year')
              .inFilter('id', additionalClassIds);

          for (final row in additionalClasses) {
            final id = row['id'].toString();

            classDetails[id] = _TimetableClass(
              id: id,
              name: row['name']?.toString() ?? 'Unknown Class',
              section: row['section']?.toString() ?? '',
              academicYear: row['academic_year']?.toString() ?? '',
            );
          }
        }
      }

      // Fetch timetable through class-teacher assignments.
      final classIds = classDetails.keys.toList();
      final List<Map<String, dynamic>> timetableRows = [];

      if (classIds.isNotEmpty) {
        final rows = await _supabase
            .from('timetable')
            .select(
              'id, class_id, subject_id, day_of_week, '
              'period_number, start_time, end_time',
            )
            .inFilter('class_id', classIds);

        for (final row in rows) {
          timetableRows.add(Map<String, dynamic>.from(row));
        }
      }

      // Fetch timetable through subject-teacher assignments.
      if (subjectIds.isNotEmpty) {
        final rows = await _supabase
            .from('timetable')
            .select(
              'id, class_id, subject_id, day_of_week, '
              'period_number, start_time, end_time',
            )
            .inFilter('subject_id', subjectIds);

        for (final row in rows) {
          timetableRows.add(Map<String, dynamic>.from(row));
        }
      }

      // Collect all referenced IDs.
      final allClassIds = timetableRows
          .map((row) => row['class_id'].toString())
          .toSet()
          .toList();

      final allSubjectIds = timetableRows
          .map((row) => row['subject_id'].toString())
          .toSet()
          .toList();

      // Load missing class details if needed.
      final missingClassIds = allClassIds
          .where((id) => !classDetails.containsKey(id))
          .toList();

      if (missingClassIds.isNotEmpty) {
        final rows = await _supabase
            .from('classes')
            .select('id, name, section, academic_year')
            .inFilter('id', missingClassIds);

        for (final row in rows) {
          final id = row['id'].toString();

          classDetails[id] = _TimetableClass(
            id: id,
            name: row['name']?.toString() ?? 'Unknown Class',
            section: row['section']?.toString() ?? '',
            academicYear: row['academic_year']?.toString() ?? '',
          );
        }
      }

      // Load missing subject names if needed.
      final missingSubjectIds = allSubjectIds
          .where((id) => !subjectNames.containsKey(id))
          .toList();

      if (missingSubjectIds.isNotEmpty) {
        final rows = await _supabase
            .from('subjects')
            .select('id, subject_name')
            .inFilter('id', missingSubjectIds);

        for (final row in rows) {
          subjectNames[row['id'].toString()] =
              row['subject_name']?.toString() ?? 'Unknown Subject';
        }
      }

      // Convert database rows into UI models.
      final Map<String, _TimetablePeriod> uniquePeriods = {};

      for (final row in timetableRows) {
        final classId = row['class_id'].toString();
        final subjectId = row['subject_id'].toString();

        final classInfo = classDetails[classId];

        if (classInfo == null) continue;

        final period = _TimetablePeriod(
          id: row['id'].toString(),
          classId: classId,
          subjectId: subjectId,
          subjectName: subjectNames[subjectId] ?? 'Unknown Subject',
          className: classInfo.name,
          section: classInfo.section,
          academicYear: classInfo.academicYear,
          day: _dayName(row['day_of_week']),
          periodNumber: _toInt(row['period_number']),
          startTime: row['start_time']?.toString() ?? '',
          endTime: row['end_time']?.toString() ?? '',
        );

        uniquePeriods[period.id] = period;
      }

      final periods = uniquePeriods.values.toList()..sort(_comparePeriods);

      if (!mounted) return;

      setState(() {
        _allPeriods = periods;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _friendlyError(error);
        _isLoading = false;
      });
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();

    if (message.contains('SocketException')) {
      return 'Internet connection is unavailable. Please try again.';
    }

    return message.replaceFirst('Exception: ', '');
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  String _dayName(dynamic value) {
    final day = _toInt(value);

    if (day < 1 || day > 6) return 'Unknown';

    return _days[day - 1];
  }

  int _comparePeriods(_TimetablePeriod a, _TimetablePeriod b) {
    final dayComparison = _days.indexOf(a.day).compareTo(_days.indexOf(b.day));

    if (dayComparison != 0) return dayComparison;

    return a.periodNumber.compareTo(b.periodNumber);
  }

  // ============================================================
  // 2. FILTERED DATA
  // ============================================================

  List<_TimetablePeriod> get _filteredPeriods {
    final query = _searchController.text.trim().toLowerCase();

    return _allPeriods.where((period) {
      final matchesSearch =
          query.isEmpty ||
          period.subjectName.toLowerCase().contains(query) ||
          period.className.toLowerCase().contains(query) ||
          period.section.toLowerCase().contains(query) ||
          period.academicYear.toLowerCase().contains(query);

      final matchesClass =
          _selectedClassId == null || period.classId == _selectedClassId;

      final matchesSubject =
          _selectedSubjectId == null || period.subjectId == _selectedSubjectId;

      return matchesSearch && matchesClass && matchesSubject;
    }).toList();
  }

  List<_TimetablePeriod> get _todayPeriods {
    return _filteredPeriods
        .where((period) => period.day == _days[_selectedDay])
        .toList()
      ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
  }

  List<String> get _classIds {
    return _allPeriods.map((p) => p.classId).toSet().toList();
  }

  List<String> get _subjectIds {
    return _allPeriods.map((p) => p.subjectId).toSet().toList();
  }

  int get _todayPeriodCount {
    final today = _days[DateTime.now().weekday.clamp(1, 6) - 1];

    return _allPeriods.where((p) => p.day == today).length;
  }

  int get _weeklyPeriodCount => _allPeriods.length;

  // ============================================================
  // 3. MAIN SCREEN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'View Timetable',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Your weekly teaching schedule',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh timetable',
            onPressed: _isLoading ? null : _loadTimetable,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoading();
    }

    if (_errorMessage != null) {
      return _buildError();
    }

    return RefreshIndicator(
      onRefresh: _loadTimetable,
      color: _primary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
        children: [
          _buildHeader(),
          const SizedBox(height: 18),
          _buildSummaryCards(),
          const SizedBox(height: 22),
          _buildViewSelector(),
          const SizedBox(height: 18),
          if (_selectedView == _TimetableView.daily) ...[
            _buildDaySelector(),
            const SizedBox(height: 18),
          ],
          _buildSearchAndFilters(),
          const SizedBox(height: 18),
          _buildViewContent(),
        ],
      ),
    );
  }

  // ============================================================
  // 4. HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Teaching Schedule',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_days.length} working days · Read only',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Academic timetable',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.calendar_month_rounded,
            size: 54,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 5. SUMMARY CARDS
  // ============================================================

  Widget _buildSummaryCards() {
    final uniqueSubjects = _subjectIds.length;
    final uniqueClasses = _classIds.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly Overview',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF17233D),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: [
            _summaryCard(
              'Assigned Subjects',
              '$uniqueSubjects',
              Icons.menu_book_outlined,
              Colors.blue,
            ),
            _summaryCard(
              'Assigned Classes',
              '$uniqueClasses',
              Icons.school_outlined,
              Colors.green,
            ),
            _summaryCard(
              'Weekly Periods',
              '$_weeklyPeriodCount',
              Icons.calendar_view_week_outlined,
              Colors.deepOrange,
            ),
            _summaryCard(
              "Today's Periods",
              '$_todayPeriodCount',
              Icons.access_time_rounded,
              Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Text(
                value,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 6. VIEW MODE SELECTOR
  // ============================================================

  Widget _buildViewSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEF7),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _viewButton('Daily', Icons.today_outlined, _TimetableView.daily),
          _viewButton(
            'Weekly',
            Icons.calendar_view_week_outlined,
            _TimetableView.weekly,
          ),
          _viewButton('List', Icons.view_list_outlined, _TimetableView.list),
        ],
      ),
    );
  }

  Widget _viewButton(String title, IconData icon, _TimetableView view) {
    final selected = _selectedView == view;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedView = view;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 5,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? _primary : Colors.blueGrey,
              ),
              const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: selected ? _primary : Colors.blueGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 7. DAY SELECTOR
  // ============================================================

  Widget _buildDaySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Day',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF17233D),
          ),
        ),
        const SizedBox(height: 11),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final selected = index == _selectedDay;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 62,
                  decoration: BoxDecoration(
                    color: selected ? _primary : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: selected ? _primary : const Color(0xFFE3E9F2),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _days[index].substring(0, 3),
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? Colors.white70 : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : _primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 8. SEARCH AND FILTERS
  // ============================================================

  Widget _buildSearchAndFilters() {
    final classes = <String, String>{};
    final subjects = <String, String>{};

    for (final period in _allPeriods) {
      classes[period.classId] = '${period.className} ${period.section}'.trim();
      subjects[period.subjectId] = period.subjectName;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFE3E9F2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFE3E9F2)),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(
              child: _filterDropdown(
                hint: 'All Classes',
                value: _selectedClassId,
                items: classes,
                onChanged: (value) {
                  setState(() {
                    _selectedClassId = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _filterDropdown(
                hint: 'All Subjects',
                value: _selectedSubjectId,
                items: subjects,
                onChanged: (value) {
                  setState(() {
                    _selectedSubjectId = value;
                  });
                },
              ),
            ),
          ],
        ),
        if (_selectedClassId != null || _selectedSubjectId != null) ...[
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _selectedClassId = null;
                  _selectedSubjectId = null;
                });
              },
              icon: const Icon(Icons.filter_alt_off, size: 16),
              label: const Text('Reset filters'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _filterDropdown({
    required String hint,
    required String? value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E9F2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E9F2)),
        ),
      ),
      hint: Text(
        hint,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text(hint, style: const TextStyle(fontSize: 12)),
        ),
        ...items.entries.map(
          (entry) => DropdownMenuItem<String>(
            value: entry.key,
            child: Text(
              entry.value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  // ============================================================
  // 9. VIEW CONTENT
  // ============================================================

  Widget _buildViewContent() {
    if (_allPeriods.isEmpty) {
      return _buildEmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'No Timetable Assigned',
        message: 'Your timetable has not been assigned yet. Please contact the school administrator.',
      );
    }

    final periods = _filteredPeriods;

    if (periods.isEmpty) {
      return _buildEmptyState(
        icon: Icons.search_off,
        title: 'No Matching Results',
        message: 'Try another search term or reset your filters.',
      );
    }

    switch (_selectedView) {
      case _TimetableView.daily:
        return _buildDailyView();

      case _TimetableView.weekly:
        return _buildWeeklyView();

      case _TimetableView.list:
        return _buildListView();
    }
  }

  // ============================================================
  // 10. DAILY VIEW
  // ============================================================

  Widget _buildDailyView() {
    final periods = _todayPeriods;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          _days[_selectedDay],
          '${periods.length} periods scheduled',
        ),
        const SizedBox(height: 13),
        if (periods.isEmpty)
          _buildEmptyState(
            icon: Icons.event_available_outlined,
            title: 'No Classes Scheduled',
            message: 'There are no periods scheduled for this day.',
          )
        else
          ...periods.map((period) => _buildPeriodCard(period)),
      ],
    );
  }

  // ============================================================
  // 11. WEEKLY VIEW
  // ============================================================

  Widget _buildWeeklyView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Weekly Schedule', 'Monday to Saturday'),
        const SizedBox(height: 13),
        ...List.generate(_days.length, (index) {
          final dayPeriods =
              _filteredPeriods.where((p) => p.day == _days[index]).toList()
                ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE8EDF5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _days[index],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _primary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${dayPeriods.length} periods',
                        style: const TextStyle(
                          fontSize: 10,
                          color: _primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (dayPeriods.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'No periods scheduled',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  )
                else
                  ...dayPeriods.map((period) => _buildCompactPeriod(period)),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ============================================================
  // 12. LIST VIEW
  // ============================================================

  Widget _buildListView() {
    final periods = [..._filteredPeriods]..sort(_comparePeriods);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('All Periods', '${periods.length} total periods'),
        const SizedBox(height: 13),
        ...periods.map((period) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (period == periods.first ||
                  periods[periods.indexOf(period) - 1].day != period.day)
                Padding(
                  padding: const EdgeInsets.only(top: 9, bottom: 9),
                  child: Text(
                    period.day,
                    style: const TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              _buildPeriodCard(period),
            ],
          );
        }),
      ],
    );
  }

  // ============================================================
  // 13. PERIOD CARDS
  // ============================================================

  Widget _buildPeriodCard(_TimetablePeriod period) {
    final color = _periodColor(period.periodNumber);

    return GestureDetector(
      onTap: () => _showPeriodDetails(period),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE7ECF4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 47,
              height: 53,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${period.periodNumber}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: color,
                    ),
                  ),
                  const Text(
                    'PERIOD',
                    style: TextStyle(fontSize: 8, color: Colors.grey),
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
                    period.subjectName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF17233D),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${period.className} · Section ${period.section}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${_formatTime(period.startTime)} – ${_formatTime(period.endTime)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactPeriod(_TimetablePeriod period) {
    return InkWell(
      onTap: () => _showPeriodDetails(period),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _periodColor(period.periodNumber)
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(
                child: Text(
                  '${period.periodNumber}',
                  style: TextStyle(
                    color: _periodColor(period.periodNumber),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    period.subjectName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${period.className} · ${period.section}',
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
            ),
            Text(
              _formatTime(period.startTime),
              style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 17, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Color _periodColor(int number) {
    const colors = [
      Colors.blue,
      Colors.green,
      Colors.deepOrange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
    ];

    return colors[(number - 1).abs() % colors.length];
  }

  // ============================================================
  // 14. PERIOD DETAILS BOTTOM SHEET
  // ============================================================

  void _showPeriodDetails(_TimetablePeriod period) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        period.subjectName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _primary,
                        ),
                      ),
                    ),
                    _detailBadge('Period ${period.periodNumber}'),
                  ],
                ),
                const SizedBox(height: 18),
                _detailRow(Icons.school_outlined, 'Class', period.className),
                _detailRow(
                  Icons.people_outline,
                  'Section',
                  period.section.isEmpty ? 'Not specified' : period.section,
                ),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'Academic Year',
                  period.academicYear.isEmpty
                      ? 'Not specified'
                      : period.academicYear,
                ),
                _detailRow(Icons.event_outlined, 'Day', period.day),
                _detailRow(
                  Icons.access_time,
                  'Start Time',
                  _formatTime(period.startTime),
                ),
                _detailRow(
                  Icons.schedule,
                  'End Time',
                  _formatTime(period.endTime),
                ),
                _detailRow(
                  Icons.timelapse,
                  'Duration',
                  _duration(period.startTime, period.endTime),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline, color: _primary, size: 18),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Timetable is read-only. Contact Admin for changes.',
                          style: TextStyle(fontSize: 11, color: _primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.blueGrey),
          const SizedBox(width: 12),
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _primary,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  // ============================================================
  // 15. TIME HELPERS
  // ============================================================

  String _formatTime(String value) {
    final parts = value.split(':');

    if (parts.length < 2) return value;

    final hour = int.tryParse(parts[0]);

    if (hour == null) return value;

    final minute = int.tryParse(parts[1]) ?? 0;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '${displayHour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} $suffix';
  }

  String _duration(String start, String end) {
    final startMinutes = _timeInMinutes(start);
    final endMinutes = _timeInMinutes(end);

    if (startMinutes == null || endMinutes == null) {
      return 'Not available';
    }

    final difference = endMinutes - startMinutes;

    if (difference <= 0) return 'Not available';

    return '$difference minutes';
  }

  int? _timeInMinutes(String value) {
    final parts = value.split(':');

    if (parts.length < 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return null;

    return hour * 60 + minute;
  }

  // ============================================================
  // 16. EMPTY / LOADING / ERROR STATES
  // ============================================================

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.blueGrey.shade300),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF17233D),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: _primary),
          SizedBox(height: 15),
          Text(
            'Loading your timetable...',
            style: TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 55,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to Load Timetable',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 9),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadTimetable,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF17233D),
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
        ),
      ],
    );
  }
}

// ============================================================
// DATA MODELS
// ============================================================

class _TimetableClass {
  final String id;
  final String name;
  final String section;
  final String academicYear;

  const _TimetableClass({
    required this.id,
    required this.name,
    required this.section,
    required this.academicYear,
  });
}

class _TimetablePeriod {
  final String id;
  final String classId;
  final String subjectId;
  final String subjectName;
  final String className;
  final String section;
  final String academicYear;
  final String day;
  final int periodNumber;
  final String startTime;
  final String endTime;

  const _TimetablePeriod({
    required this.id,
    required this.classId,
    required this.subjectId,
    required this.subjectName,
    required this.className,
    required this.section,
    required this.academicYear,
    required this.day,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
  });
}
