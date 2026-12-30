import 'dart:async';

import 'package:flutter/material.dart';

import '../myTimetable/student_my_timetable_screen.dart';

class StudentMySubjectsScreen extends StatefulWidget {
  const StudentMySubjectsScreen({super.key});

  @override
  State<StudentMySubjectsScreen> createState() =>
      _StudentMySubjectsScreenState();
}

class _StudentMySubjectsScreenState extends State<StudentMySubjectsScreen> {
  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);

  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';
  bool _sortAlphabetically = true;
  bool _isLoading = false;
  bool _hasError = false;

  final List<_Subject> _subjects = [
    _Subject(
      name: 'Mathematics',
      code: 'MATH-01',
      teacher: 'Usman Ghani',
      periods: 6,
      classroom: 'Room 01',
      schedule: 'Monday - Saturday',
      description:
          'Mathematics develops numerical, logical and problem-solving skills.',
      icon: Icons.calculate_outlined,
      color: Colors.blue,
      active: true,
    ),
    _Subject(
      name: 'English',
      code: 'ENG-01',
      teacher: 'Muhammad Hamza',
      periods: 5,
      classroom: 'Room 02',
      schedule: 'Monday - Saturday',
      description:
          'English focuses on grammar, reading, writing and communication.',
      icon: Icons.menu_book_outlined,
      color: Colors.deepPurple,
      active: true,
    ),
    _Subject(
      name: 'Urdu',
      code: 'URD-01',
      teacher: 'Ayesha Siddiqua',
      periods: 5,
      classroom: 'Room 03',
      schedule: 'Monday - Saturday',
      description:
          'Urdu develops language, reading, writing and literature skills.',
      icon: Icons.auto_stories_outlined,
      color: Colors.teal,
      active: true,
    ),
    _Subject(
      name: 'Science',
      code: 'SCI-01',
      teacher: 'Fatima Zahra',
      periods: 5,
      classroom: 'Science Lab',
      schedule: 'Monday - Friday',
      description: 'Science introduces students to nature, experiments and scientific concepts.',
      icon: Icons.science_outlined,
      color: Colors.green,
      active: true,
    ),
    _Subject(
      name: 'Islamiat',
      code: 'ISL-01',
      teacher: 'Bilal Ahmed',
      periods: 3,
      classroom: 'Room 01',
      schedule: 'Monday - Friday',
      description: 'Islamiat covers Islamic knowledge, values and teachings.',
      icon: Icons.account_balance_outlined,
      color: Colors.orange,
      active: true,
    ),
    _Subject(
      name: 'Social Studies',
      code: 'SST-01',
      teacher: 'Zainab Noor',
      periods: 3,
      classroom: 'Room 04',
      schedule: 'Monday - Friday',
      description: 'Social Studies introduces history, geography and society.',
      icon: Icons.public_outlined,
      color: Colors.pink,
      active: true,
    ),
  ];

  List<_Subject> get _filteredSubjects {
    List<_Subject> result = _subjects.where((subject) {
      final matchesSearch =
          subject.name.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ) ||
          subject.code.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ) ||
          subject.teacher.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );

      final matchesFilter =
          _selectedFilter == 'All' ||
          (_selectedFilter == 'Active' && subject.active) ||
          (_selectedFilter == 'Inactive' && !subject.active);

      return matchesSearch && matchesFilter;
    }).toList();

    if (_sortAlphabetically) {
      result.sort((a, b) => a.name.compareTo(b.name));
    }

    return result;
  }

  int get _totalTeachers =>
      _subjects.map((subject) => subject.teacher).toSet().length;

  int get _completedSubjects =>
      _subjects.where((subject) => subject.completed).length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshSubjects() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _retryLoading() async {
    await _refreshSubjects();
  }

  void _showSubjectDetails(_Subject subject) {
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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 42,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      _subjectIcon(subject, size: 54),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subject.code,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      _statusBadge(subject.active),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Subject Information',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _detailRow(
                    Icons.person_outline,
                    'Assigned Teacher',
                    subject.teacher,
                  ),
                  _detailRow(
                    Icons.schedule_outlined,
                    'Weekly Periods',
                    '${subject.periods} periods',
                  ),
                  _detailRow(
                    Icons.meeting_room_outlined,
                    'Classroom / Lab',
                    subject.classroom,
                  ),
                  _detailRow(
                    Icons.calendar_month_outlined,
                    'Class Schedule',
                    subject.schedule,
                  ),
                  _detailRow(
                    Icons.confirmation_number_outlined,
                    'Subject Code',
                    subject.code,
                  ),

                  const SizedBox(height: 18),
                  const Text(
                    'Subject Description',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subject.description,
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openTimetable();
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('View Timetable'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openTimetable() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StudentMyTimetableScreen()),
    );
  }

  Widget _subjectIcon(_Subject subject, {double size = 48}) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: subject.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(subject.icon, color: subject.color, size: size * 0.52),
    );
  }

  Widget _statusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? Colors.green.withValues(alpha: 0.10)
            : Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: active ? Colors.green.shade700 : Colors.red,
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.school_outlined, color: Colors.white, size: 21),
              SizedBox(width: 9),
              Text(
                'Student Information',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Ali Ahmed',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              _studentInfoItem('Roll Number', 'MASS-01'),
              _studentInfoItem('Class', '01'),
              _studentInfoItem('Section', 'A'),
              _studentInfoItem('Academic Year', '2026-2027'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _studentInfoItem(String title, String value) {
    return SizedBox(
      width: 125,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 9),
            Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 21,
                color: secondaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchAndFilters() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search subjects, codes or teachers...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: primaryColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Active', 'Inactive'].map((filter) {
                    final selected = _selectedFilter == filter;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        selectedColor: primaryColor,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: selected ? primaryColor : Colors.grey.shade300,
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Sort alphabetically',
              onPressed: () {
                setState(() {
                  _sortAlphabetically = !_sortAlphabetically;
                });
              },
              icon: Icon(
                Icons.sort_by_alpha,
                color: _sortAlphabetically ? primaryColor : Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _subjectCard(_Subject subject) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _subjectIcon(subject),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        color: secondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subject.code,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(subject.active),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),

          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: primaryColor.withValues(alpha: 0.10),
                child: Text(
                  subject.teacher
                      .split(' ')
                      .map((part) => part[0])
                      .take(2)
                      .join()
                      .toUpperCase(),
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.teacher,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Assigned Teacher',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${subject.periods}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  Text(
                    'Periods / Week',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showSubjectDetails(subject),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final noSubjects = _subjects.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 45),
      child: Column(
        children: [
          Icon(
            noSubjects ? Icons.menu_book_outlined : Icons.search_off_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 15),
          Text(
            noSubjects ? 'No Subjects Assigned' : 'No Matching Subjects',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            noSubjects
                ? 'Please contact your school administrator.'
                : 'Try changing your search or filter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          if (!noSubjects) ...[
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedFilter = 'All';
                });
              },
              child: const Text('Clear Search & Filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),
            const SizedBox(height: 12),
            const Text(
              'Unable to Load Subjects',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _retryLoading,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSubjects = _filteredSubjects;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Subjects',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh subjects',
            onPressed: _isLoading ? null : _refreshSubjects,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : _hasError
          ? _errorState()
          : RefreshIndicator(
              color: primaryColor,
              onRefresh: _refreshSubjects,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _studentInformationCard(),

                  const SizedBox(height: 23),

                  const Text(
                    'Subjects Overview',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: secondaryColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      _overviewCard(
                        title: 'Total Subjects',
                        count: _subjects.length,
                        icon: Icons.menu_book_outlined,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 10),
                      _overviewCard(
                        title: 'Total Teachers',
                        count: _totalTeachers,
                        icon: Icons.people_outline,
                        color: Colors.teal,
                      ),
                      const SizedBox(width: 10),
                      _overviewCard(
                        title: 'Completed',
                        count: _completedSubjects,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'My Assigned Subjects',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: secondaryColor,
                          ),
                        ),
                      ),
                      Text(
                        '${filteredSubjects.length} Subjects',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  _searchAndFilters(),

                  const SizedBox(height: 16),

                  if (filteredSubjects.isEmpty)
                    _emptyState()
                  else
                    ...filteredSubjects.map(_subjectCard),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _openTimetable,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: const Text('View My Timetable'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Center(
                    child: Text(
                      'MASS Student Portal • My Subjects',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Subject {
  final String name;
  final String code;
  final String teacher;
  final int periods;
  final String classroom;
  final String schedule;
  final String description;
  final IconData icon;
  final Color color;
  final bool active;
  final bool completed;

  const _Subject({
    required this.name,
    required this.code,
    required this.teacher,
    required this.periods,
    required this.classroom,
    required this.schedule,
    required this.description,
    required this.icon,
    required this.color,
    required this.active,
    this.completed = false,
  });
}
