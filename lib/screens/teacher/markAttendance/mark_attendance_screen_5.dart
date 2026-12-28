// STUDENT ATTENDANCE: Student List & Status Management

import 'package:flutter/material.dart';

import '../../../data/mock_attendance_data.dart';
import '../../../theme/app_theme.dart';

class StudentAttendanceList extends StatelessWidget {
  final List<MassStudent> students;
  final int totalStudents;

  final Map<String, String> attendance;
  final Map<String, String> remarks;

  final TextEditingController searchController;

  final List<String> attendanceStatuses;
  final String statusFilter;
  final String sortBy;
  final bool sortAscending;
  final bool isLocked;

  final ValueChanged<String?> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onStatusFilterChanged;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onSortDirectionChanged;
  final ValueChanged<String> onMarkAll;
  final VoidCallback onReset;
  final void Function(String studentId, String status) onStatusChanged;
  final void Function(String studentId, String remark) onRemarksChanged;
  final void Function(MassStudent student, String status) onShowStudentDetails;

  const StudentAttendanceList({
    super.key,
    required this.students,
    required this.totalStudents,
    required this.attendance,
    required this.remarks,
    required this.searchController,
    required this.attendanceStatuses,
    required this.statusFilter,
    required this.sortBy,
    required this.sortAscending,
    required this.isLocked,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onStatusFilterChanged,
    required this.onSortChanged,
    required this.onSortDirectionChanged,
    required this.onMarkAll,
    required this.onReset,
    required this.onStatusChanged,
    required this.onRemarksChanged,
    required this.onShowStudentDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            const SizedBox(height: 16),

            _buildSearchField(),

            const SizedBox(height: 14),

            _buildFilterSection(),

            const SizedBox(height: 14),

            _buildToolsSection(),

            const SizedBox(height: 16),

            const Divider(height: 1),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Student List',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${students.length} of $totalStudents',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (students.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: students.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 12);
                },
                itemBuilder: (context, index) {
                  final student = students[index];
                  final status = attendance[student.studentId] ?? 'Unmarked';

                  return _buildStudentCard(student: student, status: status);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.people_alt_outlined, color: AppTheme.primary),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Manage Student Attendance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Text(
          '$totalStudents Students',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search name, student ID or roll number',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchController.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClearSearch,
                icon: const Icon(Icons.close),
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    final filters = ['All', ...attendanceStatuses, 'Unmarked'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter by Status',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: filters.map((filter) {
            final isSelected = statusFilter == filter;

            return ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: isLocked
                  ? null
                  : (_) => onStatusFilterChanged(filter),
              selectedColor: AppTheme.primary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primary : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.primary : Colors.grey.shade300,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildToolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attendance Tools',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: sortBy,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Sort By',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Name', child: Text('Name')),
                  DropdownMenuItem(
                    value: 'Roll Number',
                    child: Text('Roll Number'),
                  ),
                  DropdownMenuItem(value: 'Status', child: Text('Status')),
                ],
                onChanged: isLocked
                    ? null
                    : (value) {
                        if (value != null) {
                          onSortChanged(value);
                        }
                      },
              ),
            ),

            const SizedBox(width: 8),

            IconButton(
              tooltip: sortAscending ? 'Ascending' : 'Descending',
              onPressed: isLocked ? null : onSortDirectionChanged,
              icon: Icon(
                sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              ),
              style: IconButton.styleFrom(
                foregroundColor: AppTheme.primary,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildToolButton(
              label: 'Mark All Present',
              icon: Icons.done_all,
              color: Colors.green,
              onPressed: isLocked ? null : () => onMarkAll('Present'),
            ),

            _buildToolButton(
              label: 'Mark All Absent',
              icon: Icons.remove_done,
              color: Colors.red,
              onPressed: isLocked ? null : () => onMarkAll('Absent'),
            ),

            _buildToolButton(
              label: 'Reset',
              icon: Icons.refresh,
              color: Colors.orange,
              onPressed: isLocked ? null : onReset,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      ),
    );
  }

  Widget _buildStudentCard({
    required MassStudent student,
    required String status,
  }) {
    final statusColor = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.10),
                child: Text(
                  student.initials,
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
                      student.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'ID: ${student.studentId}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      'Roll No: ${student.rollNumber}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Student Details',
                    onPressed: () {
                      onShowStudentDetails(student, status);
                    },
                    icon: Icon(
                      Icons.info_outline,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: attendanceStatuses.map((item) {
              return _buildStatusButton(
                studentId: student.studentId,
                label: item,
                selectedStatus: status,
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          TextFormField(
            key: ValueKey('remark-${student.studentId}'),
            initialValue: remarks[student.studentId] ?? '',
            enabled: !isLocked,
            onChanged: (value) {
              onRemarksChanged(student.studentId, value);
            },
            decoration: InputDecoration(
              hintText: 'Add attendance remark (optional)',
              prefixIcon: const Icon(Icons.edit_note, size: 20),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
            ),
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton({
    required String studentId,
    required String label,
    required String selectedStatus,
  }) {
    final isSelected = selectedStatus == label;
    final color = _getStatusColor(label);

    return OutlinedButton(
      onPressed: isLocked ? null : () => onStatusChanged(studentId, label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? Colors.white : color,
        backgroundColor: isSelected ? color : Colors.transparent,
        side: BorderSide(color: color.withValues(alpha: 0.7)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.person_search_outlined,
              size: 42,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              'No students found',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Try changing your search or filter.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      case 'Late':
        return Colors.orange;
      case 'Leave':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}

// Next file connection: File 6 ke preview aur student-details dialogs, File 1 ke callbacks ke zariye is file ke student cards se open honge.
