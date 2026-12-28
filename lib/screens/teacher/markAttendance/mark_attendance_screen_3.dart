// CLASS ATTENDANCE: Setup & Configuration

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class AttendanceSetupCard extends StatelessWidget {
  final List<String> classNames;
  final List<String> sections;
  final List<String> subjects;
  final List<String> periods;

  final String? selectedClassName;
  final String? selectedSection;
  final String? selectedSubject;
  final String? selectedPeriod;

  final String selectedDate;
  final String teacherName;

  final int totalStudents;
  final bool isLocked;

  final ValueChanged<String?> onClassChanged;
  final ValueChanged<String?> onSectionChanged;
  final ValueChanged<String?> onSubjectChanged;
  final ValueChanged<String?> onPeriodChanged;

  final VoidCallback onSelectDate;
  final VoidCallback onLoadStudents;

  const AttendanceSetupCard({
    super.key,
    required this.classNames,
    required this.sections,
    required this.subjects,
    required this.periods,
    required this.selectedClassName,
    required this.selectedSection,
    required this.selectedSubject,
    required this.selectedPeriod,
    required this.selectedDate,
    required this.teacherName,
    required this.totalStudents,
    required this.isLocked,
    required this.onClassChanged,
    required this.onSectionChanged,
    required this.onSubjectChanged,
    required this.onPeriodChanged,
    required this.onSelectDate,
    required this.onLoadStudents,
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
            Row(
              children: [
                Icon(Icons.settings_outlined, color: AppTheme.primary),
                const SizedBox(width: 8),
                const Text(
                  'Attendance Setup',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 18),

            _buildDropdown(
              label: 'Select Class',
              value: selectedClassName,
              items: classNames,
              onChanged: onClassChanged,
            ),

            const SizedBox(height: 12),

            _buildDropdown(
              label: 'Select Section',
              value: selectedSection,
              items: sections,
              onChanged: onSectionChanged,
            ),

            const SizedBox(height: 12),

            _buildDropdown(
              label: 'Select Subject',
              value: selectedSubject,
              items: subjects,
              onChanged: onSubjectChanged,
            ),

            const SizedBox(height: 12),

            _buildDropdown(
              label: 'Select Period',
              value: selectedPeriod,
              items: periods,
              onChanged: onPeriodChanged,
            ),

            const SizedBox(height: 16),

            InkWell(
              onTap: isLocked ? null : onSelectDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Attendance Date',
                  prefixIcon: const Icon(Icons.calendar_month),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabled: !isLocked,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(selectedDate),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          teacherName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  _buildInfoRow('Class', selectedClassName ?? 'Not selected'),

                  const SizedBox(height: 6),

                  _buildInfoRow('Section', selectedSection ?? 'Not selected'),

                  const SizedBox(height: 6),

                  _buildInfoRow('Enrolled Students', totalStudents.toString()),
                ],
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isLocked ? null : onLoadStudents,
                icon: const Icon(Icons.people_outline),
                label: const Text('Load Students'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: AppTheme.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(value: item, child: Text(item));
      }).toList(),
      onChanged: isLocked ? null : onChanged,
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

// Next file connection: File 4 ki AttendanceSummary class, File 1 se milne wale live attendance counts ko display karegi.
