import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class StudentMyAcademicPerformanceScreen extends StatefulWidget {
  const StudentMyAcademicPerformanceScreen({super.key});

  @override
  State<StudentMyAcademicPerformanceScreen> createState() =>
      _StudentMyAcademicPerformanceScreenState();
}

class _StudentMyAcademicPerformanceScreenState
    extends State<StudentMyAcademicPerformanceScreen> {
  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF5F7FB);

  final List<String> _examinations = [
    'First Term Examination',
    'Mid Term Examination',
    'Second Term Examination',
    'Final Term Examination',
    'Annual Examination',
  ];

  String _selectedExamination = 'Final Term Examination';

  bool _isLoading = false;
  bool _hasError = false;
  bool _hasAcademicRecords = true;

  DateTime _lastUpdated = DateTime.now();

  final List<_ExamResult> _examResults = [
    _ExamResult(
      name: 'First Term Examination',
      marks: [82, 76, 74, 80, 85, 63],
      totalMarks: 600,
      teacherRemarks: 'Good start. Continue working consistently.',
      principalRemarks: 'Keep improving your academic performance.',
    ),
    _ExamResult(
      name: 'Mid Term Examination',
      marks: [88, 80, 78, 84, 88, 72],
      totalMarks: 600,
      teacherRemarks: 'Your progress is encouraging. Improve written practice.',
      principalRemarks: 'Good academic progress. Keep it up.',
    ),
    _ExamResult(
      name: 'Second Term Examination',
      marks: [90, 83, 79, 86, 89, 73],
      totalMarks: 600,
      teacherRemarks: 'Good progress in most subjects.',
      principalRemarks: 'Continue focusing on weaker subjects.',
    ),
    _ExamResult(
      name: 'Final Term Examination',
      marks: [92, 85, 81, 88, 90, 74],
      totalMarks: 600,
      teacherRemarks: 'Excellent effort. Continue improving Social Studies.',
      principalRemarks: 'A commendable academic performance.',
    ),
    _ExamResult(
      name: 'Annual Examination',
      marks: [92, 85, 81, 88, 90, 74],
      totalMarks: 600,
      teacherRemarks: 'Annual result preview using illustrative data.',
      principalRemarks: 'This is sample annual examination data.',
    ),
  ];

  final List<_SubjectInfo> _subjects = [
    _SubjectInfo(
      name: 'Mathematics',
      code: 'MATH-01',
      teacher: 'Usman Ghani',
      icon: Icons.calculate_outlined,
      color: Colors.blue,
      description: 'Numerical skills, calculations and problem-solving.',
      remarks: 'Excellent problem-solving skills.',
    ),
    _SubjectInfo(
      name: 'English',
      code: 'ENG-01',
      teacher: 'Muhammad Hamza',
      icon: Icons.menu_book_outlined,
      color: Colors.deepPurple,
      description: 'Grammar, reading, writing and communication.',
      remarks: 'Improve writing practice.',
    ),
    _SubjectInfo(
      name: 'Urdu',
      code: 'URD-01',
      teacher: 'Ayesha Siddiqua',
      icon: Icons.auto_stories_outlined,
      color: Colors.teal,
      description: 'Urdu language, reading and literature.',
      remarks: 'Good language understanding.',
    ),
    _SubjectInfo(
      name: 'Science',
      code: 'SCI-01',
      teacher: 'Fatima Zahra',
      icon: Icons.science_outlined,
      color: Colors.green,
      description: 'Scientific concepts and practical understanding.',
      remarks: 'Good conceptual understanding.',
    ),
    _SubjectInfo(
      name: 'Islamiat',
      code: 'ISL-01',
      teacher: 'Bilal Ahmed',
      icon: Icons.account_balance_outlined,
      color: Colors.orange,
      description: 'Islamic knowledge, values and teachings.',
      remarks: 'Good understanding of the subject.',
    ),
    _SubjectInfo(
      name: 'Social Studies',
      code: 'SST-01',
      teacher: 'Zainab Noor',
      icon: Icons.public_outlined,
      color: Colors.pink,
      description: 'History, geography and society.',
      remarks: 'Needs more revision and practice.',
    ),
  ];

  _ExamResult get _currentResult {
    return _examResults.firstWhere(
      (result) => result.name == _selectedExamination,
    );
  }

  int get _obtainedMarks =>
      _currentResult.marks.fold(0, (sum, marks) => sum + marks);

  int get _totalMarks => _currentResult.totalMarks;

  double get _percentage =>
      _totalMarks == 0 ? 0 : (_obtainedMarks / _totalMarks) * 100;

  int get _passedSubjects =>
      _currentResult.marks.where((marks) => marks >= 40).length;

  String get _overallGrade => _grade(_percentage);

  String _grade(double percentage) {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }

  List<double> get _subjectPercentages {
    return _currentResult.marks.map((marks) => marks.toDouble()).toList();
  }

  int get _highestSubjectIndex {
    return _currentResult.marks.indexOf(_currentResult.marks.reduce(math.max));
  }

  int get _lowestSubjectIndex {
    return _currentResult.marks.indexOf(_currentResult.marks.reduce(math.min));
  }

  String get _performanceTrend {
    final currentIndex = _examinations.indexOf(_selectedExamination);

    if (currentIndex == 0) return 'First examination result';

    final previous = _examResults[currentIndex - 1];
    final previousPercentage =
        (previous.marks.fold(0, (sum, value) => sum + value) /
            previous.totalMarks) *
        100;

    if (_percentage > previousPercentage) {
      return 'Performance improving';
    }

    if (_percentage < previousPercentage) {
      return 'Performance declining';
    }

    return 'Performance unchanged';
  }

  double get _attendancePercentage => 92;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _lastUpdated = DateTime.now();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  String get _formattedLastUpdated {
    final hour = _lastUpdated.hour.toString().padLeft(2, '0');
    final minute = _lastUpdated.minute.toString().padLeft(2, '0');

    return '${_lastUpdated.day}/${_lastUpdated.month}/${_lastUpdated.year} at $hour:$minute';
  }

  void _showSubjectDetails(int index) {
    final subject = _subjects[index];
    final marks = _currentResult.marks[index];
    final percentage = marks.toDouble();
    final grade = _grade(percentage);
    final passed = marks >= 40;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _subjectIcon(subject, 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: secondaryColor,
                              ),
                            ),
                            Text(
                              subject.code,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      _gradeBadge(grade),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Examination Performance',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 14),
                  _detailRow(
                    Icons.assignment_outlined,
                    'Examination',
                    _selectedExamination,
                  ),
                  _detailRow(
                    Icons.score_outlined,
                    'Obtained Marks',
                    '$marks / 100',
                  ),
                  _detailRow(
                    Icons.percent_outlined,
                    'Percentage',
                    '${percentage.toStringAsFixed(1)}%',
                  ),
                  _detailRow(Icons.grade_outlined, 'Grade', grade),
                  _detailRow(
                    Icons.check_circle_outline,
                    'Result Status',
                    passed ? 'Passed' : 'Failed',
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Teacher Information',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  _detailRow(
                    Icons.person_outline,
                    'Assigned Teacher',
                    subject.teacher,
                  ),
                  _detailRow(
                    Icons.comment_outlined,
                    'Teacher Feedback',
                    subject.remarks,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Subject Description',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subject.description,
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close'),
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

  void _showDetailedMarksheet(_ExamResult result) {
    final obtained = result.marks.fold(0, (sum, marks) => sum + marks);
    final percentage = obtained / result.totalMarks * 100;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.88,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Detailed Marksheet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                          color: secondaryColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [primaryColor, secondaryColor],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.school, color: Colors.white, size: 35),
                              SizedBox(height: 8),
                              Text(
                                'MASS SCHOOL',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'STUDENT RESULT CARD',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        _detailRow(
                          Icons.person_outline,
                          'Student Name',
                          'Ali Ahmed',
                        ),
                        _detailRow(
                          Icons.badge_outlined,
                          'Roll Number',
                          'MASS-01',
                        ),
                        _detailRow(
                          Icons.class_outlined,
                          'Class / Section',
                          '01 / A',
                        ),
                        _detailRow(
                          Icons.calendar_month_outlined,
                          'Academic Year',
                          '2026-2027',
                        ),
                        _detailRow(
                          Icons.assignment_outlined,
                          'Examination',
                          result.name,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Subject-wise Marks',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _marksheetTable(result),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _summaryRow(
                                'Obtained Marks',
                                '$obtained / ${result.totalMarks}',
                              ),
                              _summaryRow(
                                'Percentage',
                                '${percentage.toStringAsFixed(1)}%',
                              ),
                              _summaryRow('Overall Grade', _grade(percentage)),
                              _summaryRow(
                                'Result Status',
                                result.marks.every((m) => m >= 40)
                                    ? 'PASS'
                                    : 'FAIL',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Class Teacher Remarks',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(result.teacherRemarks),
                        const SizedBox(height: 14),
                        const Text(
                          'Principal Remarks',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(result.principalRemarks),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showMessage(
                                'PDF marksheet preview only. PDF generation will be added later.',
                              );
                            },
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Download Marksheet PDF'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _marksheetTable(_ExamResult result) {
    return Table(
      border: TableBorder.all(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
      ),
      columnWidths: const {
        0: FlexColumnWidth(2.1),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: backgroundColor),
          children: [
            _tableCell('Subject', bold: true),
            _tableCell('Marks', bold: true),
            _tableCell('Grade', bold: true),
          ],
        ),
        ...List.generate(_subjects.length, (index) {
          final marks = result.marks[index];
          return TableRow(
            children: [
              _tableCell(_subjects[index].name),
              _tableCell('$marks / 100'),
              _tableCell(_grade(marks.toDouble())),
            ],
          );
        }),
      ],
    );
  }

  Widget _tableCell(String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 11),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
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

  Widget _gradeBadge(String grade) {
    final color = grade == 'F' ? Colors.red : Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        grade,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _subjectIcon(_SubjectInfo subject, double size) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: subject.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(subject.icon, color: subject.color, size: size * 0.53),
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
              Icon(Icons.school_outlined, color: Colors.white),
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
          const SizedBox(height: 17),
          const Text(
            'Ali Ahmed',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 20,
            runSpacing: 13,
            children: [
              _studentInfo('Roll Number', 'MASS-01'),
              _studentInfo('Class', '01'),
              _studentInfo('Section', 'A'),
              _studentInfo('Academic Year', '2026-2027'),
              _studentInfo('Class Teacher', 'Muhammad Hamza'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _studentInfo(String title, String value) {
    return SizedBox(
      width: 130,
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
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: (MediaQuery.of(context).size.width - 44) / 2,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: secondaryColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
          ),
        ],
      ],
    );
  }

  Widget _examinationSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedExamination,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: primaryColor),
          items: _examinations.map((examination) {
            return DropdownMenuItem(
              value: examination,
              child: Text(examination, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedExamination = value;
            });
          },
        ),
      ),
    );
  }

  Widget _subjectPerformanceCard(int index) {
    final subject = _subjects[index];
    final marks = _currentResult.marks[index];
    final percentage = marks.toDouble();
    final grade = _grade(percentage);
    final passed = marks >= 40;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _subjectIcon(subject, 43),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      subject.code,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _gradeBadge(grade),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Text(
                '$marks / 100',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: secondaryColor,
                ),
              ),
              const Spacer(),
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: passed
                      ? Colors.green.withValues(alpha: 0.10)
                      : Colors.red.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  passed ? 'Passed' : 'Failed',
                  style: TextStyle(
                    color: passed ? Colors.green : Colors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: passed ? subject.color : Colors.red,
            ),
          ),
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showSubjectDetails(index),
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _analyticsCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Performance Trend',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            'Examination-wise percentage comparison',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 175,
            width: double.infinity,
            child: CustomPaint(
              painter: _LineChartPainter(
                values: _examResults
                    .map(
                      (result) =>
                          result.marks.fold(0, (s, m) => s + m) /
                          result.totalMarks *
                          100,
                    )
                    .toList(),
                selectedIndex: _examinations.indexOf(_selectedExamination),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['First', 'Mid', 'Second', 'Final', 'Annual']
                .map(
                  (label) => Text(
                    label,
                    style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _subjectComparisonCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subject-wise Comparison',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...List.generate(_subjects.length, (index) {
            final subject = _subjects[index];
            final marks = _currentResult.marks[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                children: [
                  SizedBox(
                    width: 105,
                    child: Text(
                      subject.name,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: marks / 100,
                        minHeight: 9,
                        color: subject.color,
                        backgroundColor: Colors.grey.shade200,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    width: 35,
                    child: Text(
                      '$marks%',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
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

  Widget _examinationHistory() {
    final history = _examResults
        .where((result) => result.name != 'Annual Examination')
        .toList();

    return Column(
      children: history.map((result) {
        final obtained = result.marks.fold(0, (sum, marks) => sum + marks);
        final percentage = obtained / result.totalMarks * 100;

        return Container(
          margin: const EdgeInsets.only(bottom: 11),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_outlined, color: primaryColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      result.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  _gradeBadge(_grade(percentage)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '$obtained / ${result.totalMarks}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showDetailedMarksheet(result),
                  child: const Text('View Result'),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _attendanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined, color: primaryColor),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Attendance Summary',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                '${_attendancePercentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _attendancePercentage / 100,
              minHeight: 9,
              color: Colors.green,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _attendanceValue('School Days', '200'),
              _attendanceValue('Present', '184'),
              _attendanceValue('Absent', '16'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Attendance is displayed separately and is not included in marks calculation.',
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _attendanceValue(String title, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _teacherRemarks() {
    final remarks = [
      ['Mathematics', 'Excellent problem-solving skills.'],
      ['English', 'Improve writing practice.'],
      ['Science', 'Good conceptual understanding.'],
      ['General Remarks', _currentResult.teacherRemarks],
    ];

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: remarks.map((remark) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.chat_bubble_outline,
                  color: primaryColor,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remark[0],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        remark[1],
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _academicInsights() {
    final highest = _subjects[_highestSubjectIndex];
    final lowest = _subjects[_lowestSubjectIndex];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.insights_outlined, color: primaryColor),
              SizedBox(width: 9),
              Text(
                'Academic Highlights',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 17),
          _insightRow(
            icon: Icons.emoji_events_outlined,
            color: Colors.orange,
            title: 'Highest Scoring Subject',
            subject: highest.name,
            percentage: '${_currentResult.marks[_highestSubjectIndex]}%',
          ),
          const Divider(height: 24),
          _insightRow(
            icon: Icons.trending_down,
            color: Colors.red,
            title: 'Needs Improvement',
            subject: lowest.name,
            percentage: '${_currentResult.marks[_lowestSubjectIndex]}%',
          ),
          const Divider(height: 24),
          Row(
            children: [
              Icon(
                _performanceTrend == 'Performance improving'
                    ? Icons.trending_up
                    : Icons.insights_outlined,
                color: Colors.green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _performanceTrend,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Improvement Area: Give additional revision time to ${lowest.name}.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const SizedBox(height: 7),
          Text(
            'Academic Strength: Continue practising ${highest.name}.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _insightRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subject,
    required String percentage,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 3),
              Text(
                subject,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Text(
          percentage,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _downloadReportSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showMessage(
                  'Academic report PDF generation will be implemented later.',
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Download Academic Report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _showMessage('Share report feature will be implemented later.');
              },
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share Academic Report'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 12),
            const Text(
              'Unable to Load Academic Records',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Please try again.', textAlign: TextAlign.center),
            const SizedBox(height: 14),
            ElevatedButton(onPressed: _refreshData, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(
              Icons.assessment_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            const Text(
              'No Academic Records Available',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: secondaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your examination results will appear here once published by your school.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noExaminationResults() {
    return Container(
      padding: const EdgeInsets.all(25),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.assignment_late_outlined,
            color: Colors.grey.shade400,
            size: 45,
          ),
          const SizedBox(height: 10),
          const Text(
            'No Examination Results',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            'Results for this examination have not been published.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceContent() {
    if (!_hasAcademicRecords) return _emptyState();

    if (_currentResult.marks.isEmpty) {
      return _noExaminationResults();
    }

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: _refreshData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _studentInformationCard(),
          const SizedBox(height: 23),

          _sectionTitle('Academic Overview'),
          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _overviewCard(
                title: 'Overall Percentage',
                value: '${_percentage.toStringAsFixed(1)}%',
                subtitle: 'Current examination',
                icon: Icons.track_changes_outlined,
                color: Colors.blue,
              ),
              _overviewCard(
                title: 'Overall Grade',
                value: _overallGrade,
                subtitle: 'Current grade',
                icon: Icons.workspace_premium_outlined,
                color: Colors.green,
              ),
              _overviewCard(
                title: 'Total Subjects',
                value: '${_subjects.length}',
                subtitle: 'Enrolled subjects',
                icon: Icons.menu_book_outlined,
                color: Colors.deepPurple,
              ),
              _overviewCard(
                title: 'Passed Subjects',
                value: '$_passedSubjects',
                subtitle: 'Out of ${_subjects.length} subjects',
                icon: Icons.check_circle_outline,
                color: Colors.teal,
              ),
            ],
          ),

          const SizedBox(height: 24),
          _sectionTitle(
            'Examination Selector',
            subtitle: 'Select an examination to view its results.',
          ),
          const SizedBox(height: 12),
          _examinationSelector(),

          const SizedBox(height: 24),
          _sectionTitle(
            'Subject-wise Performance',
            subtitle: 'Marks, grades and result status for each subject.',
          ),
          const SizedBox(height: 13),

          ...List.generate(
            _subjects.length,
            (index) => _subjectPerformanceCard(index),
          ),

          const SizedBox(height: 12),
          _sectionTitle('Performance Analytics'),
          const SizedBox(height: 12),
          _analyticsCard(),
          const SizedBox(height: 13),
          _subjectComparisonCard(),

          const SizedBox(height: 24),
          _sectionTitle('Examination History'),
          const SizedBox(height: 12),
          _examinationHistory(),

          const SizedBox(height: 15),
          _sectionTitle('Attendance Impact on Academic Performance'),
          const SizedBox(height: 12),
          _attendanceCard(),

          const SizedBox(height: 24),
          _sectionTitle('Teacher Remarks & Feedback'),
          const SizedBox(height: 12),
          _teacherRemarks(),

          const SizedBox(height: 24),
          _sectionTitle('Academic Performance Insights'),
          const SizedBox(height: 12),
          _academicInsights(),

          const SizedBox(height: 24),
          _sectionTitle('Download & Share Report'),
          const SizedBox(height: 12),
          _downloadReportSection(),

          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text(
                  'Last Updated: $_formattedLastUpdated',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                ),
                const SizedBox(height: 8),
                Text(
                  'MASS Student Portal • Academic Performance',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Academic Performance',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _refreshData,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Download Report',
            onPressed: () {
              _showMessage(
                'PDF preview only. Actual PDF generation will be added later.',
              );
            },
            icon: const Icon(Icons.download_outlined),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : _hasError
          ? _errorState()
          : _buildPerformanceContent(),
    );
  }
}

class _SubjectInfo {
  final String name;
  final String code;
  final String teacher;
  final IconData icon;
  final Color color;
  final String description;
  final String remarks;

  const _SubjectInfo({
    required this.name,
    required this.code,
    required this.teacher,
    required this.icon,
    required this.color,
    required this.description,
    required this.remarks,
  });
}

class _ExamResult {
  final String name;
  final List<int> marks;
  final int totalMarks;
  final String teacherRemarks;
  final String principalRemarks;

  const _ExamResult({
    required this.name,
    required this.marks,
    required this.totalMarks,
    required this.teacherRemarks,
    required this.principalRemarks,
  });
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final int selectedIndex;

  _LineChartPainter({required this.values, required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const left = 34.0;
    const right = 12.0;
    const top = 14.0;
    const bottom = 20.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = const Color(0xFF2563EB).withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;

    final pointPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    for (int i = 0; i <= 4; i++) {
      final y = top + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = left + (chartWidth / (values.length - 1)) * i;
      final normalized = ((values[i] - 50) / 50).clamp(0.0, 1.0);
      final y = top + chartHeight * (1 - normalized);

      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, top + chartHeight)
      ..lineTo(points.first.dx, top + chartHeight)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);

    for (int i = 0; i < points.length; i++) {
      final isSelected = i == selectedIndex;

      canvas.drawCircle(
        points[i],
        isSelected ? 6 : 4,
        Paint()..color = isSelected ? Colors.orange : const Color(0xFF2563EB),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '${values[i].toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 9,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: Colors.grey.shade700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(points[i].dx - textPainter.width / 2, points[i].dy - 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
