import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AdminManageClassesScreen extends StatefulWidget {
  const AdminManageClassesScreen({super.key});

  @override
  State<AdminManageClassesScreen> createState() =>
      _AdminManageClassesScreenState();
}

class _AdminManageClassesScreenState extends State<AdminManageClassesScreen> {
  int _selectedIndex = 0;

  final _formKey = GlobalKey<FormState>();

  final _classNameController = TextEditingController();
  final _classCodeController = TextEditingController();
  final _sectionController = TextEditingController();
  final _academicYearController = TextEditingController();
  final _roomNumberController = TextEditingController();
  final _capacityController = TextEditingController();

  String _classStatus = 'Active';

  @override
  void dispose() {
    _classNameController.dispose();
    _classCodeController.dispose();
    _sectionController.dispose();
    _academicYearController.dispose();
    _roomNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // =====================================================
  // BOTTOM NAVIGATION SECTIONS
  //
  // 1. Add New Class       (Current Implementation)
  // 2. All Classes         (Future Implementation)
  // 3. Class Management    (Future Implementation)
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Manage Classes')),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildAddClassSection(),
          _buildAllClassesSection(),
          _buildClassManagementSection(),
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
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Add Class',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'All Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Management',
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SECTION 1: ADD NEW CLASS
  // =====================================================

  Widget _buildAddClassSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeading(
              'Create New Class',
              'Enter the basic information of the class.',
              Icons.add_circle_outline,
            ),

            const SizedBox(height: 24),

            _buildTextField(
              controller: _classNameController,
              label: 'Class Name',
              hint: 'e.g. Class 1',
              icon: Icons.school_outlined,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _classCodeController,
              label: 'Class Code',
              hint: 'e.g. 01',
              icon: Icons.tag,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _sectionController,
              label: 'Section',
              hint: 'e.g. A',
              icon: Icons.category_outlined,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _academicYearController,
              label: 'Academic Year',
              hint: 'e.g. 2026-2027',
              icon: Icons.calendar_today_outlined,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _roomNumberController,
              label: 'Room Number (Optional)',
              hint: 'e.g. Room 01',
              icon: Icons.meeting_room_outlined,
              required: false,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _capacityController,
              label: 'Student Capacity (Optional)',
              hint: 'e.g. 40',
              icon: Icons.groups_outlined,
              required: false,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _classStatus,
              decoration: InputDecoration(
                labelText: 'Class Status',
                prefixIcon: const Icon(Icons.toggle_on_outlined),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _classStatus = value;
                  });
                }
              },
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saveClass,
                icon: const Icon(Icons.save_outlined),
                label: const Text(
                  'Create Class',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // SECTION 2: ALL CLASSES
  // =====================================================
  //
  // FUTURE FEATURES:
  // - Display all existing classes.
  // - Search classes by name or code.
  // - Filter by academic year.
  // - View class details.
  //
  // DATABASE:
  // Integration will use the existing classes table
  // after verifying its actual columns.
  // =====================================================

  Widget _buildAllClassesSection() {
    return _buildComingSoonSection(
      title: 'All Classes',
      description:
          'Existing classes, search and class details '
          'will be displayed here.',
      icon: Icons.list_alt_outlined,
    );
  }

  // =====================================================
  // SECTION 3: CLASS MANAGEMENT
  // =====================================================
  //
  // FUTURE FEATURES:
  // - View class details.
  // - Edit class information.
  // - Activate / Deactivate classes.
  // - View class capacity.
  // - View total enrolled students.
  //
  // IMPORTANT:
  // This section manages class records only.
  // Teacher and student allocations are NOT handled here.
  // =====================================================

  Widget _buildClassManagementSection() {
    return _buildComingSoonSection(
      title: 'Class Management',
      description:
          'View, edit, activate and deactivate '
          'existing class records.',
      icon: Icons.settings_outlined,
    );
  }

  // =====================================================
  // SEPARATE MODULE: MANAGE ALLOCATIONS
  // File: admin_manage_allocations_screen.dart
  // =====================================================
  //
  // This module handles three separate allocation types:
  //
  // 1. TEACHER → CLASS ALLOCATION
  //    Assign teachers to specific classes.
  //
  // 2. TEACHER → SUBJECT ALLOCATION
  //    Assign teachers to specific subjects/courses.
  //
  // 3. STUDENT → CLASS ALLOCATION
  //    Assign students to specific classes.
  //
  // IMPORTANT:
  // These allocation operations will be implemented
  // inside Admin Manage Allocations screen.
  // They are NOT part of Manage Classes.
  // =====================================================

  // =====================================================
  // FUTURE CLASS FEATURES - NOT IMPLEMENTED YET
  // =====================================================
  //
  // 1. Class Timetable
  // 2. Class Attendance Summary
  // 3. Class Performance Reports
  // 4. Student Strength Report
  // 5. Previous Academic Year Records
  //
  // These are class-related features, not allocations.
  // =====================================================

  // =====================================================
  // SAVE CLASS
  // Current stage: UI validation only.
  // Supabase database integration is not connected.
  // =====================================================

  void _saveClass() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final classData = {
      'class_name': _classNameController.text.trim(),
      'class_code': _classCodeController.text.trim(),
      'section': _sectionController.text.trim(),
      'academic_year': _academicYearController.text.trim(),
      'room_number': _roomNumberController.text.trim(),
      'student_capacity': _capacityController.text.trim(),
      'status': _classStatus,
    };

    // Temporary UI confirmation.
    // This data is not saved to Supabase yet.

    debugPrint('Class Form Data: $classData');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Class form validated successfully. Database not connected yet.',
        ),
      ),
    );
  }

  // =====================================================
  // REUSABLE TEXT FIELD
  // =====================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return '$label is required';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppTheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.border),
        ),
      ),
    );
  }

  // =====================================================
  // REUSABLE SECTION HEADING
  // =====================================================

  Widget _buildSectionHeading(String title, String subtitle, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.primary, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // TEMPORARY PLACEHOLDER FOR FUTURE SECTIONS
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
