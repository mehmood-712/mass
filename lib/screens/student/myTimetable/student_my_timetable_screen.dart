import 'dart:async';

import 'package:flutter/material.dart';

class StudentMyTimetableScreen extends StatefulWidget {
  const StudentMyTimetableScreen({super.key});

  @override
  State<StudentMyTimetableScreen> createState() =>
      _StudentMyTimetableScreenState();
}

class _StudentMyTimetableScreenState extends State<StudentMyTimetableScreen> {
  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF5F7FB);

  final List<String> _days = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  final List<String> _dayShortNames = const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  final List<String> _viewModes = const ['Daily', 'Weekly', 'All Periods'];

  // Automatically select today's day.
  // Sunday is not included in the school timetable.
  int _selectedDay = DateTime.now().weekday <= 6
      ? DateTime.now().weekday - 1
      : 0;

  int _selectedView = 0;

  late DateTime _currentTime;
  Timer? _clockTimer;

  bool _isRefreshing = false;

  // --------------------------------------------------
  // DUMMY STUDENT INFORMATION
  // Replace with StudentProvider data during integration.
  // --------------------------------------------------

  final String _studentName = 'Ali Ahmed';
  final String _studentClass = 'Class 01';
  final String _section = 'A';
  final String _rollNumber = 'MASS-01';
  final String _academicYear = '2026–2027';

  // --------------------------------------------------
  // DUMMY TIMETABLE DATA
  // Compatible with the existing timetable structure:
  // class_id, subject_id, day_of_week, period_number,
  // start_time, end_time.
  // --------------------------------------------------

  late final List<_TimetableEntry> _timetable = [
    _entry(
      1,
      'Mathematics',
      'Usman Ghani',
      '08:00',
      '08:40',
      classroom: 'Room 01',
      days: [1, 2, 3, 4, 5, 6],
    ),
    _entry(
      2,
      'English',
      'Muhammad Hamza',
      '08:40',
      '09:20',
      classroom: 'Room 02',
      days: [1, 2, 3, 4, 5, 6],
    ),
    _entry(
      3,
      'Science',
      'Fatima Zahra',
      '09:20',
      '10:00',
      classroom: 'Science Lab',
      days: [1, 2, 3, 4, 5, 6],
    ),
    _entry(
      4,
      'Urdu',
      'Ayesha Siddiqua',
      '10:00',
      '10:40',
      classroom: 'Room 03',
      days: [1, 2, 3, 4, 5, 6],
    ),
    _entry(
      5,
      'Islamiat',
      'Bilal Ahmed',
      '11:10',
      '11:50',
      classroom: 'Room 01',
      days: [1, 2, 3, 4, 5],
    ),
    _entry(
      6,
      'Social Studies',
      'Zainab Noor',
      '11:50',
      '12:30',
      classroom: 'Room 04',
      days: [1, 2, 3, 4, 5],
    ),
  ];

  _TimetableEntry _entry(
    int period,
    String subject,
    String teacher,
    String start,
    String end, {
    String? classroom,
    required List<int> days,
  }) {
    return _TimetableEntry(
      periodNumber: period,
      subject: subject,
      teacher: teacher,
      startTime: start,
      endTime: end,
      classroom: classroom,
      days: days,
    );
  }

  // --------------------------------------------------
  // BREAK TIMINGS
  // --------------------------------------------------

  final List<_BreakSlot> _breaks = const [
    _BreakSlot(
      title: 'Short Break',
      startTime: '10:40',
      endTime: '11:10',
      icon: Icons.coffee_outlined,
    ),
    _BreakSlot(
      title: 'Lunch Break',
      startTime: '12:30',
      endTime: '13:00',
      icon: Icons.restaurant_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _currentTime = DateTime.now();

    // Update period status every minute.
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------
  // DATE AND TIME HELPERS
  // --------------------------------------------------

  String get _selectedDayName => _days[_selectedDay];

  bool get _isToday {
    return DateTime.now().weekday == _selectedDay + 1;
  }

  String get _formattedDate {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${_currentTime.day} '
        '${months[_currentTime.month - 1]} '
        '${_currentTime.year}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;

    final minute = dateTime.minute.toString().padLeft(2, '0');

    final period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  DateTime _timeFor(String time) {
    final parts = time.split(':');

    return DateTime(
      _currentTime.year,
      _currentTime.month,
      _currentTime.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  // --------------------------------------------------
  // TIMETABLE HELPERS
  // --------------------------------------------------

  List<_TimetableEntry> _entriesForDay(int dayNumber) {
    final entries = _timetable
        .where((entry) => entry.days.contains(dayNumber))
        .toList();

    entries.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

    return entries;
  }

  _PeriodStatus _getPeriodStatus(_TimetableEntry entry) {
    // For other days, show Scheduled status.
    if (!_isToday) {
      return _PeriodStatus.scheduled;
    }

    final start = _timeFor(entry.startTime);
    final end = _timeFor(entry.endTime);

    if (_currentTime.isBefore(start)) {
      return _PeriodStatus.upcoming;
    }

    if (!_currentTime.isBefore(end)) {
      return _PeriodStatus.completed;
    }

    return _PeriodStatus.current;
  }

  String _remainingTime(_TimetableEntry entry) {
    final end = _timeFor(entry.endTime);

    final difference = end.difference(_currentTime);

    if (difference.isNegative) {
      return '0 min remaining';
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);

    if (hours > 0) {
      return '$hours hr $minutes min remaining';
    }

    return '$minutes min remaining';
  }

  _TimetableEntry? get _currentEntry {
    if (!_isToday) return null;

    for (final entry in _entriesForDay(_selectedDay + 1)) {
      if (_getPeriodStatus(entry) == _PeriodStatus.current) {
        return entry;
      }
    }

    return null;
  }

  _TimetableEntry? get _nextEntry {
    if (!_isToday) return null;

    for (final entry in _entriesForDay(_selectedDay + 1)) {
      if (_getPeriodStatus(entry) == _PeriodStatus.upcoming) {
        return entry;
      }
    }

    return null;
  }

  // --------------------------------------------------
  // REFRESH AND NAVIGATION ACTIONS
  // --------------------------------------------------

  Future<void> _refreshTimetable() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    // Dummy refresh delay.
    // Later this will refresh timetable data from Supabase.
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _currentTime = DateTime.now();
      _isRefreshing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Timetable refreshed successfully.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _goToToday() {
    final today = DateTime.now().weekday;

    setState(() {
      _selectedDay = today >= 1 && today <= 6 ? today - 1 : 0;

      _selectedView = 0;
    });
  }

  void _selectDay(int index) {
    setState(() {
      _selectedDay = index;
    });
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // No bottom navigation bar.
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: primaryColor,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Go back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'My Timetable',
          style: TextStyle(
            color: primaryColor,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Go to today',
            onPressed: _goToToday,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
          IconButton(
            tooltip: 'Refresh timetable',
            onPressed: _isRefreshing ? null : _refreshTimetable,
            icon: _isRefreshing
                ? const SizedBox(
                    height: 19,
                    width: 19,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _refreshTimetable,
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: [
                  _buildStudentInformationCard(),

                  const SizedBox(height: 20),

                  _buildCurrentClassSection(),

                  const SizedBox(height: 22),

                  _buildViewModeSelector(),

                  const SizedBox(height: 18),

                  if (_selectedView != 2) ...[
                    _buildDaySelector(),
                    const SizedBox(height: 20),
                  ],

                  if (_selectedView == 0) _buildDailyView(),

                  if (_selectedView == 1) _buildWeeklyView(),

                  if (_selectedView == 2) _buildAllPeriodsView(),

                  const SizedBox(height: 22),

                  _buildLastUpdated(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // 1. STUDENT INFORMATION CARD
  // --------------------------------------------------

  Widget _buildStudentInformationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                child: Text(
                  _studentName
                      .split(' ')
                      .map((part) => part.isNotEmpty ? part[0] : '')
                      .take(2)
                      .join()
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STUDENT INFORMATION',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _studentName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.school_outlined,
                color: Colors.white70,
                size: 25,
              ),
            ],
          ),

          const SizedBox(height: 18),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _studentInfoChip(Icons.class_outlined, _studentClass),
              _studentInfoChip(Icons.groups_outlined, 'Section $_section'),
              _studentInfoChip(Icons.badge_outlined, _rollNumber),
            ],
          ),

          const SizedBox(height: 15),

          Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: Colors.white70,
                size: 17,
              ),
              const SizedBox(width: 7),
              const Text(
                'Academic Year',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const Spacer(),
              Text(
                _academicYear,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _studentInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 2. CURRENT CLASS AND NEXT CLASS HIGHLIGHT
  // --------------------------------------------------

  Widget _buildCurrentClassSection() {
    final current = _currentEntry;
    final next = _nextEntry;

    if (current == null && next == null) {
      return const SizedBox.shrink();
    }

    if (current != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF2FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFB8D0FF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.radio_button_checked,
                  color: Color(0xFF16734A),
                  size: 17,
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'CURRENTLY IN CLASS',
                    style: TextStyle(
                      color: Color(0xFF16734A),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                _statusBadge(_PeriodStatus.current),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              current.subject,
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${current.teacher} • '
              'Period ${current.periodNumber}',
              style: const TextStyle(color: Color(0xFF52627A), fontSize: 12),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(Icons.access_time, size: 15, color: primaryColor),
                const SizedBox(width: 5),
                Text(
                  '${current.startTime} – ${current.endTime}',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  _remainingTime(current),
                  style: const TextStyle(
                    color: Color(0xFF16734A),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE0E8F3)),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.upcoming_outlined, color: primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEXT CLASS',
                  style: TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  next!.subject,
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${next.teacher} • '
                  '${next.startTime} – ${next.endTime}',
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 3. VIEW MODE SELECTOR
  // --------------------------------------------------

  Widget _buildViewModeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEF6),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: List.generate(_viewModes.length, (index) {
          final selected = _selectedView == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedView = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.16),
                            blurRadius: 7,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _viewModes[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF64748B),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // --------------------------------------------------
  // 4. DAY SELECTOR
  // --------------------------------------------------

  Widget _buildDaySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Select Day',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const Spacer(),
            if (_isToday)
              const Text(
                'TODAY',
                style: TextStyle(
                  color: Color(0xFF16734A),
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 0.6,
                ),
              ),
          ],
        ),

        const SizedBox(height: 11),

        Row(
          children: List.generate(_days.length, (index) {
            final selected = _selectedDay == index;
            final today = DateTime.now().weekday == index + 1;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _days.length - 1 ? 0 : 6,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: () => _selectDay(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: selected ? primaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: selected
                            ? primaryColor
                            : const Color(0xFFE1E7F0),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _dayShortNames[index],
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          height: 5,
                          width: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: today
                                ? (selected
                                      ? Colors.white
                                      : const Color(0xFF16A36A))
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // 5. DAILY TIMETABLE
  // --------------------------------------------------

  Widget _buildDailyView() {
    final entries = _entriesForDay(_selectedDay + 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          '$_selectedDayName Schedule',
          '${entries.length} periods scheduled',
        ),

        const SizedBox(height: 13),

        if (entries.isEmpty)
          _buildEmptyState(_selectedDayName)
        else
          ..._buildDailyItems(entries),
      ],
    );
  }

  List<Widget> _buildDailyItems(List<_TimetableEntry> entries) {
    final widgets = <Widget>[];

    for (final entry in entries) {
      widgets.add(_buildPeriodCard(entry));

      final breakSlot = _breakAfterPeriod(entry.periodNumber);

      if (breakSlot != null) {
        widgets.add(_buildBreakCard(breakSlot));
      } else {
        widgets.add(const SizedBox(height: 11));
      }
    }

    return widgets;
  }

  // Short Break is after Period 4.
  // Lunch Break is after Period 6.
  _BreakSlot? _breakAfterPeriod(int periodNumber) {
    if (periodNumber == 4) {
      return _breaks[0];
    }

    if (periodNumber == 6) {
      return _breaks[1];
    }

    return null;
  }

  Widget _buildPeriodCard(_TimetableEntry entry) {
    final status = _getPeriodStatus(entry);

    final isCurrent = status == _PeriodStatus.current;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isCurrent ? const Color(0xFF65B88B) : const Color(0xFFE4EAF2),
          width: isCurrent ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Period ${entry.periodNumber}',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              _statusBadge(status),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: _subjectColor(entry.subject).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _subjectIcon(entry.subject),
                  color: _subjectColor(entry.subject),
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.subject,
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 14,
                          color: Color(0xFF718096),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            entry.teacher,
                            style: const TextStyle(
                              color: Color(0xFF718096),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (entry.classroom != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.room_outlined,
                            size: 14,
                            color: Color(0xFF718096),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            entry.classroom!,
                            style: const TextStyle(
                              color: Color(0xFF718096),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Divider(height: 1, color: Colors.grey.shade200),

          const SizedBox(height: 11),

          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: primaryColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '${entry.startTime} – ${entry.endTime}',
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (isCurrent)
                Text(
                  _remainingTime(entry),
                  style: const TextStyle(
                    color: Color(0xFF16734A),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PERIOD STATUS BADGE
  // --------------------------------------------------

  Widget _statusBadge(_PeriodStatus status) {
    late final String label;
    late final Color color;
    late final Color background;

    switch (status) {
      case _PeriodStatus.current:
        label = 'Current';
        color = const Color(0xFF16734A);
        background = const Color(0xFFE5F5EC);
        break;

      case _PeriodStatus.upcoming:
        label = 'Upcoming';
        color = const Color(0xFF2563A6);
        background = const Color(0xFFEAF2FF);
        break;

      case _PeriodStatus.completed:
        label = 'Completed';
        color = const Color(0xFF64748B);
        background = const Color(0xFFF0F2F5);
        break;

      case _PeriodStatus.scheduled:
        label = 'Scheduled';
        color = const Color(0xFF7655A6);
        background = const Color(0xFFF2ECFA);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BREAK CARD
  // --------------------------------------------------

  Widget _buildBreakCard(_BreakSlot breakSlot) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Icon(breakSlot.icon, size: 17, color: const Color(0xFF9A7B35)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              breakSlot.title,
              style: const TextStyle(
                color: Color(0xFF8A7139),
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          Text(
            '${breakSlot.startTime} – ${breakSlot.endTime}',
            style: const TextStyle(
              color: Color(0xFF8A7139),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 6. WEEKLY TIMETABLE
  // --------------------------------------------------

  Widget _buildWeeklyView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Weekly Timetable', 'Monday – Saturday'),

        const SizedBox(height: 13),

        ...List.generate(_days.length, (index) {
          final entries = _entriesForDay(index + 1);

          final isToday = DateTime.now().weekday == index + 1;

          return Container(
            margin: const EdgeInsets.only(bottom: 13),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isToday
                    ? const Color(0xFF9DB9E9)
                    : const Color(0xFFE4EAF2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _days[index],
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(width: 8),

                    if (isToday)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5F5EC),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'TODAY',
                          style: TextStyle(
                            color: Color(0xFF16734A),
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                    const Spacer(),

                    Text(
                      '${entries.length} periods',
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 11),

                if (entries.isEmpty)
                  const Text(
                    'No classes scheduled for this day.',
                    style: TextStyle(color: Color(0xFF8A94A5), fontSize: 12),
                  )
                else
                  ...entries.map((entry) => _buildWeeklyPeriodRow(entry)),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWeeklyPeriodRow(_TimetableEntry entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 29,
            height: 29,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${entry.periodNumber}',
              style: const TextStyle(
                color: primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.subject,
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.teacher,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Text(
            '${entry.startTime}\n${entry.endTime}',
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 7. ALL PERIODS VIEW
  // --------------------------------------------------

  Widget _buildAllPeriodsView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('All Period Timings', 'School daily schedule'),

        const SizedBox(height: 13),

        ...List.generate(6, (index) {
          final entry = _timetable.firstWhere(
            (item) => item.periodNumber == index + 1,
          );

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE4EAF2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0FA),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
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
                        'Period ${index + 1}',
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.startTime} – ${entry.endTime}',
                        style: const TextStyle(
                          color: Color(0xFF718096),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.schedule_rounded,
                  color: Color(0xFF8A98AA),
                  size: 20,
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 5),

        _buildBreakTimingsCard(),
      ],
    );
  }

  Widget _buildBreakTimingsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0E2B9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.free_breakfast_outlined,
                color: Color(0xFF94742D),
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Break Timings',
                style: TextStyle(
                  color: Color(0xFF80662A),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          ..._breaks.map((breakSlot) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      breakSlot.title,
                      style: const TextStyle(
                        color: Color(0xFF80662A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${breakSlot.startTime} – '
                    '${breakSlot.endTime}',
                    style: const TextStyle(
                      color: Color(0xFF80662A),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

  // --------------------------------------------------
  // 8. EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState(String day) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4EAF2)),
      ),
      child: Column(
        children: [
          Container(
            height: 68,
            width: 68,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF0FA),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: primaryColor,
              size: 32,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'No Timetable Available',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'There are no classes scheduled for $day. '
            'Please check another day.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF718096),
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          OutlinedButton.icon(
            onPressed: _goToToday,
            icon: const Icon(Icons.today_outlined, size: 17),
            label: const Text('Go to Today'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: const BorderSide(color: primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 9. LAST UPDATED INFORMATION
  // --------------------------------------------------

  Widget _buildLastUpdated() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF1F7),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF64748B),
            size: 16,
          ),

          const SizedBox(width: 8),

          const Expanded(
            child: Text(
              'Timetable last checked',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 10),
            ),
          ),

          Text(
            _formatTime(_currentTime),
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REUSABLE SECTION HEADING
  // --------------------------------------------------

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF718096), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SUBJECT COLORS
  // --------------------------------------------------

  Color _subjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return const Color(0xFF356CCB);

      case 'english':
        return const Color(0xFF8A5BC2);

      case 'science':
        return const Color(0xFF24966D);

      case 'urdu':
        return const Color(0xFFD18A36);

      case 'islamiat':
        return const Color(0xFF26969A);

      default:
        return const Color(0xFF64748B);
    }
  }

  // --------------------------------------------------
  // SUBJECT ICONS
  // --------------------------------------------------

  IconData _subjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return Icons.calculate_outlined;

      case 'english':
        return Icons.menu_book_outlined;

      case 'science':
        return Icons.science_outlined;

      case 'urdu':
        return Icons.translate_rounded;

      case 'islamiat':
        return Icons.account_balance_outlined;

      default:
        return Icons.school_outlined;
    }
  }
}

// ======================================================
// TIMETABLE MODELS
// ======================================================

enum _PeriodStatus { current, upcoming, completed, scheduled }

class _TimetableEntry {
  final int periodNumber;
  final String subject;
  final String teacher;
  final String startTime;
  final String endTime;
  final String? classroom;
  final List<int> days;

  const _TimetableEntry({
    required this.periodNumber,
    required this.subject,
    required this.teacher,
    required this.startTime,
    required this.endTime,
    required this.days,
    this.classroom,
  });
}

class _BreakSlot {
  final String title;
  final String startTime;
  final String endTime;
  final IconData icon;

  const _BreakSlot({
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.icon,
  });
}
