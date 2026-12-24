import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AdminManageAllocationsScreen extends StatefulWidget {
  const AdminManageAllocationsScreen({super.key});

  @override
  State<AdminManageAllocationsScreen> createState() =>
      _AdminManageAllocationsScreenState();
}

class _AdminManageAllocationsScreenState
    extends State<AdminManageAllocationsScreen> {
  int _selectedIndex = 0;

  // =====================================================
  // BOTTOM NAVIGATION SECTIONS
  //
  // 1. Teacher → Class Allocation
  // 2. Teacher → Subject Allocation
  // 3. Student → Class Allocation
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(
        title: const Text('Manage Allocations'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildTeacherClassAllocationSection(),
          _buildTeacherSubjectAllocationSection(),
          _buildStudentClassAllocationSection(),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surface,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Teacher-Class',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Teacher-Subject',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups),
            label: 'Student-Class',
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SECTION 1: TEACHER → CLASS ALLOCATION
  // =====================================================
  //
  // FUTURE FEATURES:
  // - Select a teacher.
  // - Select a class.
  // - Assign teacher to class.
  // - View existing teacher-class allocations.
  // - Change or remove an allocation.
  //
  // Actual database relationships will be verified
  // before Supabase integration.
  // =====================================================

  Widget _buildTeacherClassAllocationSection() {
    return _buildComingSoonSection(
      title: 'Teacher → Class Allocation',
      description:
          'Assign teachers to specific classes and '
          'view their existing class assignments.',
      icon: Icons.school_outlined,
    );
  }

  // =====================================================
  // SECTION 2: TEACHER → SUBJECT ALLOCATION
  // =====================================================
  //
  // FUTURE FEATURES:
  // - Select a teacher.
  // - Select a subject/course.
  // - Assign subject to teacher.
  // - View existing teacher-subject allocations.
  // - Change or remove an allocation.
  //
  // Actual database relationships will be verified
  // before Supabase integration.
  // =====================================================

  Widget _buildTeacherSubjectAllocationSection() {
    return _buildComingSoonSection(
      title: 'Teacher → Subject Allocation',
      description:
          'Assign subjects or courses to teachers '
          'and view their existing subject assignments.',
      icon: Icons.menu_book_outlined,
    );
  }

  // =====================================================
  // SECTION 3: STUDENT → CLASS ALLOCATION
  // =====================================================
  //
  // FUTURE FEATURES:
  // - Select a student.
  // - Select a class.
  // - Assign student to class.
  // - View existing student-class allocations.
  // - Transfer student to another class.
  //
  // Actual database relationships will be verified
  // before Supabase integration.
  // =====================================================

  Widget _buildStudentClassAllocationSection() {
    return _buildComingSoonSection(
      title: 'Student → Class Allocation',
      description:
          'Assign students to classes and manage '
          'their existing class assignments or transfers.',
      icon: Icons.groups_outlined,
    );
  }

  // =====================================================
  // REUSABLE PLACEHOLDER FOR FUTURE SECTIONS
  // =====================================================

  Widget _buildComingSoonSection({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 55, color: AppTheme.primary),

            const SizedBox(height: 16),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Coming Soon',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
