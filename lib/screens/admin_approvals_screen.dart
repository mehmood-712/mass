import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AdminApprovalsScreen extends StatefulWidget {
  const AdminApprovalsScreen({super.key});

  @override
  State<AdminApprovalsScreen> createState() => _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState extends State<AdminApprovalsScreen> {
  int _selectedIndex = 0;

  final List<_RequestSection> _sections = const [
    _RequestSection(
      title: 'Leave Requests',
      subtitle: 'Review student leave applications.',
      icon: Icons.event_note_outlined,
      message: 'No leave requests available.',
      description:
          'Student leave applications will appear here '
          'for Admin approval or rejection.',
    ),
    _RequestSection(
      title: 'Attendance Corrections',
      subtitle: 'Review attendance correction applications.',
      icon: Icons.fact_check_outlined,
      message: 'No correction requests available.',
      description:
          'Student attendance correction requests '
          'will appear here.',
    ),
    _RequestSection(
      title: 'Student Profile Updates',
      subtitle: 'Review student information changes.',
      icon: Icons.manage_accounts_outlined,
      message: 'No profile update requests available.',
      description:
          'Requests for changing student name, contact, '
          'address and other information will appear here.',
    ),
    _RequestSection(
      title: 'Teacher Requests',
      subtitle: 'Review administrative teacher requests.',
      icon: Icons.school_outlined,
      message: 'No teacher requests available.',
      description:
          'Teacher leave, class allocation and timetable '
          'change requests will appear here.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedSection = _sections[_selectedIndex];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Review Requests')),
      body: _buildSection(selectedSection),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surface,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note_outlined),
            activeIcon: Icon(Icons.event_note),
            label: 'Leave',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            activeIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts_outlined),
            activeIcon: Icon(Icons.manage_accounts),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Teacher',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(_RequestSection section) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            section.subtitle,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                Icon(section.icon, size: 48, color: AppTheme.primary),
                const SizedBox(height: 16),
                Text(
                  section.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  section.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  final String description;

  const _RequestSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.message,
    required this.description,
  });
}
