import 'package:flutter/material.dart';

import '../../../data/mock_attendance_data.dart';
import '../../../features/student/student_provider.dart';

import 'package:provider/provider.dart';

class StudentProfileScreen extends StatelessWidget {
  final MassStudent? student;

  const StudentProfileScreen({super.key, this.student});

  static const Color navyBlue = Color(0xFF002366);
  static const Color darkBlue = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF4F6FA);

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, provider, child) {
        final currentStudent =
            student ??
            (provider.students.isNotEmpty ? provider.students.first : null);

        if (currentStudent == null) {
          return Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              title: const Text('Student Profile'),
              backgroundColor: navyBlue,
              foregroundColor: Colors.white,
            ),
            body: const Center(
              child: Text('Student information not available.'),
            ),
          );
        }

        final active = provider.isStudentActive(currentStudent.id);

        final history = provider.getEnrollmentHistory(currentStudent.id);

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: navyBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Student Profile',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _profileHeader(currentStudent, active),
                      const SizedBox(height: 20),
                      _buildSection(
                        title: 'Personal Information',
                        icon: Icons.person_outline,
                        children: [
                          _infoRow('Full Name', currentStudent.name),
                          _infoRow('Father Name', currentStudent.fatherName),
                          _infoRow('Gender', 'Not available'),
                          _infoRow('Date of Birth', 'Not available'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSection(
                        title: 'Admission Information',
                        icon: Icons.assignment_outlined,
                        children: [
                          _infoRow('Student ID', currentStudent.studentId),
                          _infoRow(
                            'Admission / Roll Number',
                            currentStudent.rollNumber,
                          ),
                          _infoRow('Admission Class', currentStudent.className),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSection(
                        title: 'Academic Information',
                        icon: Icons.school_outlined,
                        children: [
                          _infoRow('Current Class', currentStudent.className),
                          _infoRow('Section', currentStudent.section),
                          _infoRow(
                            'Roll Number',
                            currentStudent.rollNumber,
                            highlight: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSection(
                        title: 'Class Assignment History',
                        icon: Icons.history,
                        children: history.isEmpty
                            ? [const Text('No assignment history available.')]
                            : history
                                  .map(
                                    (entry) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            color: navyBlue,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(child: Text(entry)),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'MASS Student Profile',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileHeader(MassStudent student, bool active) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navyBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: Text(
                student.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            student.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            student.studentId,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: active
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: active ? Colors.greenAccent : Colors.redAccent,
              ),
            ),
            child: Text(
              active ? 'Active Student' : 'Inactive Student',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: navyBlue, size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: navyBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: highlight ? navyBlue : Colors.black87,
                fontSize: 13,
                fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
