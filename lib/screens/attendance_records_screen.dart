import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_attendance_data.dart';
import '../features/attendance/attendance_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AttendanceRecordsScreen extends StatefulWidget {
  final String? studentId;

  const AttendanceRecordsScreen({super.key, this.studentId});

  @override
  State<AttendanceRecordsScreen> createState() =>
      _AttendanceRecordsScreenState();
}

class _AttendanceRecordsScreenState extends State<AttendanceRecordsScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<String> _filters = ['All', 'Present', 'Absent', 'Leave', 'Late'];

  bool get _isStudentView => widget.studentId != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MassAttendanceRecord> _getFilteredRecords(
    List<MassAttendanceRecord> allRecords,
  ) {
    return allRecords.where((record) {
      final matchesStudent =
          !_isStudentView || record.studentId == widget.studentId;

      final matchesFilter =
          _selectedFilter == 'All' ||
          record.status.toLowerCase() == _selectedFilter.toLowerCase();

      final query = _searchQuery.toLowerCase().trim();

      final matchesSearch =
          _isStudentView ||
          query.isEmpty ||
          record.studentName.toLowerCase().contains(query) ||
          record.rollNumber.toLowerCase().contains(query) ||
          record.className.toLowerCase().contains(query);

      return matchesStudent && matchesFilter && matchesSearch;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  int _countByStatus(List<MassAttendanceRecord> records, String status) {
    if (status == 'All') {
      return records.length;
    }

    return records
        .where((record) => record.status.toLowerCase() == status.toLowerCase())
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = context.watch<AttendanceProvider>();

    final allRecords = attendanceProvider.attendanceRecords
        .where(
          (record) => !_isStudentView || record.studentId == widget.studentId,
        )
        .toList();

    final records = _getFilteredRecords(allRecords);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(_isStudentView ? 'My Attendance' : 'Attendance Records'),
        actions: [
          if (!_isStudentView)
            IconButton(
              onPressed: _showDateInfo,
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SectionHeader(
                    title: _isStudentView
                        ? 'My Attendance History'
                        : 'Attendance History',
                    subtitle: _isStudentView
                        ? 'Review your attendance records'
                        : 'Review student attendance records',
                  ),
                  const SizedBox(height: 20),
                  _buildSummaryCard(allRecords),
                  if (!_isStudentView) ...[
                    const SizedBox(height: 20),
                    _buildSearchField(),
                  ],
                  const SizedBox(height: 18),
                  const SectionHeader(
                    title: 'Filter Records',
                    subtitle: 'Select a status to narrow results',
                  ),
                  const SizedBox(height: 12),
                  _buildFilterList(allRecords),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: 'Records',
                    subtitle: '${records.length} records found',
                    trailing: IconButton(
                      tooltip: 'Clear filters',
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (records.isEmpty)
                    const EmptyState(
                      title: 'No Records Found',
                      message: 'No attendance records are available for this selection.',
                      icon: Icons.search_off_rounded,
                    )
                  else
                    ...records.map((record) => _buildRecordCard(record)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(List<MassAttendanceRecord> records) {
    final total = records.length;
    final present = _countByStatus(records, 'Present');
    final absent = _countByStatus(records, 'Absent');
    final leave = _countByStatus(records, 'Leave');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Record Summary',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _summaryValue('Total', total, AppTheme.primary),
                ),
                Expanded(
                  child: _summaryValue('Present', present, AppTheme.present),
                ),
                Expanded(
                  child: _summaryValue('Absent', absent, AppTheme.absent),
                ),
                Expanded(child: _summaryValue('Leave', leave, AppTheme.leave)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryValue(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search student, roll number or class',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
    );
  }

  Widget _buildFilterList(List<MassAttendanceRecord> records) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text('$filter (${_countByStatus(records, filter)})'),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              selectedColor: AppTheme.primary.withValues(alpha: 0.12),
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.primary : AppTheme.divider,
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecordCard(MassAttendanceRecord record) {
    final formattedDate = _formatDate(record.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: Text(
                record.studentName.isNotEmpty
                    ? record.studentName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.studentName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${record.className} • Roll ${record.rollNumber}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      if (record.time.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          record.time,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(status: record.status),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedFilter = 'All';
    });
  }

  void _showDateInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Date range selection will be available soon.'),
      ),
    );
  }
}
