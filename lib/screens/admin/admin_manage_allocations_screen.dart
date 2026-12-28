import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AdminManageAllocationsScreen extends StatefulWidget {
  const AdminManageAllocationsScreen({super.key});

  @override
  State<AdminManageAllocationsScreen> createState() =>
      _AdminManageAllocationsScreenState();
}

class _AdminManageAllocationsScreenState
    extends State<AdminManageAllocationsScreen> {
  int _selectedIndex = 0;

  // SEARCH CONTROLLERS
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _subjectSearchController =
      TextEditingController();
  final TextEditingController _studentSearchController =
      TextEditingController();

  // MOCK TEACHERS
  final List<String> _teachers = [
    'Muhammad Hamza',
    'Ayesha Siddiqua',
    'Usman Ghani',
    'Fatima Zahra',
    'Bilal Ahmed',
    'Zainab Noor',
  ];

  // MOCK CLASSES
  final List<String> _classes = [
    'Class 1 - Section A',
    'Class 2 - Section A',
    'Class 3 - Section B',
    'Class 4 - Section A',
    'Class 5 - Section B',
  ];

  // MOCK SUBJECTS
  final List<String> _subjects = [
    'Mathematics',
    'English',
    'Urdu',
    'Science',
    'Computer Science',
    'Islamiat',
  ];

  // MOCK STUDENTS
  final List<Map<String, String>> _students = [
    {
      'name': 'Hamza Yousaf',
      'studentId': 'MASS-01-01-2025-001',
      'rollNumber': '01',
    },
    {
      'name': 'Aiman Siddiqui',
      'studentId': 'MASS-01-01-2025-002',
      'rollNumber': '02',
    },
    {
      'name': 'Abdullah Qureshi',
      'studentId': 'MASS-01-01-2025-003',
      'rollNumber': '03',
    },
    {
      'name': 'Ali Raza',
      'studentId': 'MASS-01-02-2025-004',
      'rollNumber': '04',
    },
    {
      'name': 'Fatima Noor',
      'studentId': 'MASS-01-02-2025-005',
      'rollNumber': '05',
    },
    {
      'name': 'Usman Ahmed',
      'studentId': 'MASS-01-03-2025-006',
      'rollNumber': '06',
    },
  ];

  // ALLOCATION RECORDS
  final List<Map<String, dynamic>> _allocations = [];
  final List<Map<String, dynamic>> _subjectAllocations = [];
  final List<Map<String, dynamic>> _studentAllocations = [];

  // TEACHER-CLASS FILTERS
  String _selectedClassFilter = 'All';
  String _selectedRoleFilter = 'All';
  String _sortBy = 'Teacher Name';
  bool _sortAscending = true;

  // TEACHER-SUBJECT FILTERS
  String _selectedSubjectTeacherFilter = 'All';
  String _selectedSubjectFilter = 'All';
  String _subjectSortBy = 'Teacher Name';
  bool _subjectSortAscending = true;

  // STUDENT-CLASS FILTERS
  String _selectedStudentClassFilter = 'All';
  String _selectedStudentSectionFilter = 'All';
  String _studentSortBy = 'Student Name';
  bool _studentSortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    _subjectSearchController.dispose();
    _studentSearchController.dispose();
    super.dispose();
  }

  // =====================================================
  // MAIN SCREEN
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
  // TEACHER → CLASS ALLOCATION
  // =====================================================

  Widget _buildTeacherClassAllocationSection() {
    final searchText = _searchController.text.trim().toLowerCase();

    final filteredAllocations = _allocations.where((allocation) {
      final teacher = allocation['teacher'].toString().toLowerCase();
      final className = allocation['class'].toString().toLowerCase();

      final isClassTeacher = allocation['isClassTeacher'] == true;
      final role = isClassTeacher ? 'class teacher' : 'other teacher';

      final matchesSearch =
          searchText.isEmpty ||
          teacher.contains(searchText) ||
          className.contains(searchText) ||
          role.contains(searchText);

      final matchesClass =
          _selectedClassFilter == 'All' ||
          allocation['class'] == _selectedClassFilter;

      final matchesRole =
          _selectedRoleFilter == 'All' ||
          (_selectedRoleFilter == 'Class Teacher' && isClassTeacher) ||
          (_selectedRoleFilter == 'Other Teacher' && !isClassTeacher);

      return matchesSearch && matchesClass && matchesRole;
    }).toList();

    filteredAllocations.sort((a, b) {
      final firstValue = _sortBy == 'Teacher Name'
          ? a['teacher'].toString().toLowerCase()
          : a['class'].toString().toLowerCase();

      final secondValue = _sortBy == 'Teacher Name'
          ? b['teacher'].toString().toLowerCase()
          : b['class'].toString().toLowerCase();

      final comparison = firstValue.compareTo(secondValue);
      return _sortAscending ? comparison : -comparison;
    });

    final classTeacherCount = _allocations
        .where((item) => item['isClassTeacher'] == true)
        .length;

    final assignedClasses = _allocations
        .map((item) => item['class'])
        .toSet()
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading('Teacher → Class Allocation'),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Allocations',
                  value: _allocations.length.toString(),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Class Teachers',
                  value: classTeacherCount.toString(),
                  icon: Icons.person_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildSummaryCard(
            title: 'Classes with Assignments',
            value: assignedClasses.toString(),
            icon: Icons.class_outlined,
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAllocationDialog(),
              icon: const Icon(Icons.add),
              label: const Text('New Allocation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeading('Allocation Records'),
          const SizedBox(height: 12),

          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: _searchDecoration(
              hint: 'Search teacher, class or role...',
              controller: _searchController,
            ),
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _selectedClassFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Class',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Classes')),
              ..._classes.map(
                (className) =>
                    DropdownMenuItem(value: className, child: Text(className)),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedClassFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedRoleFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All Roles')),
              DropdownMenuItem(
                value: 'Class Teacher',
                child: Text('Class Teacher'),
              ),
              DropdownMenuItem(
                value: 'Other Teacher',
                child: Text('Other Teacher'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedRoleFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _sortBy,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sort By',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Teacher Name',
                      child: Text('Teacher Name'),
                    ),
                    DropdownMenuItem(
                      value: 'Class Name',
                      child: Text('Class Name'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sortBy = value ?? 'Teacher Name';
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _sortAscending
                    ? 'Ascending Order'
                    : 'Descending Order',
                onPressed: () {
                  setState(() {
                    _sortAscending = !_sortAscending;
                  });
                },
                icon: Icon(
                  _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _resetButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _selectedClassFilter = 'All';
                _selectedRoleFilter = 'All';
                _sortBy = 'Teacher Name';
                _sortAscending = true;
              });
            },
          ),

          const SizedBox(height: 16),

          _resultsCount(filteredAllocations.length, _allocations.length),

          const SizedBox(height: 12),

          if (filteredAllocations.isEmpty)
            _buildEmptyState()
          else
            ...filteredAllocations.map((allocation) {
              final index = _allocations.indexOf(allocation);
              return _buildAllocationCard(allocation, index);
            }),
        ],
      ),
    );
  }

  // =====================================================
  // TEACHER → SUBJECT ALLOCATION
  // =====================================================

  Widget _buildTeacherSubjectAllocationSection() {
    final searchText = _subjectSearchController.text.trim().toLowerCase();

    final filteredAllocations = _subjectAllocations.where((allocation) {
      final teacher = allocation['teacher'].toString().toLowerCase();
      final subject = allocation['subject'].toString().toLowerCase();

      final matchesSearch =
          searchText.isEmpty ||
          teacher.contains(searchText) ||
          subject.contains(searchText);

      final matchesTeacher =
          _selectedSubjectTeacherFilter == 'All' ||
          allocation['teacher'] == _selectedSubjectTeacherFilter;

      final matchesSubject =
          _selectedSubjectFilter == 'All' ||
          allocation['subject'] == _selectedSubjectFilter;

      return matchesSearch && matchesTeacher && matchesSubject;
    }).toList();

    filteredAllocations.sort((a, b) {
      final firstValue = _subjectSortBy == 'Teacher Name'
          ? a['teacher'].toString().toLowerCase()
          : a['subject'].toString().toLowerCase();

      final secondValue = _subjectSortBy == 'Teacher Name'
          ? b['teacher'].toString().toLowerCase()
          : b['subject'].toString().toLowerCase();

      final comparison = firstValue.compareTo(secondValue);
      return _subjectSortAscending ? comparison : -comparison;
    });

    final assignedTeachers = _subjectAllocations
        .map((item) => item['teacher'])
        .toSet()
        .length;

    final assignedSubjects = _subjectAllocations
        .map((item) => item['subject'])
        .toSet()
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading('Teacher → Subject Allocation'),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Allocations',
                  value: _subjectAllocations.length.toString(),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Assigned Teachers',
                  value: assignedTeachers.toString(),
                  icon: Icons.people_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildSummaryCard(
            title: 'Assigned Subjects',
            value: assignedSubjects.toString(),
            icon: Icons.menu_book_outlined,
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showSubjectAllocationDialog(),
              icon: const Icon(Icons.add),
              label: const Text('New Subject Allocation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeading('Subject Allocation Records'),
          const SizedBox(height: 12),

          TextField(
            controller: _subjectSearchController,
            onChanged: (_) => setState(() {}),
            decoration: _searchDecoration(
              hint: 'Search teacher or subject...',
              controller: _subjectSearchController,
            ),
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _selectedSubjectTeacherFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Teacher',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Teachers')),
              ..._teachers.map(
                (teacher) =>
                    DropdownMenuItem(value: teacher, child: Text(teacher)),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedSubjectTeacherFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedSubjectFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Subject',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Subjects')),
              ..._subjects.map(
                (subject) =>
                    DropdownMenuItem(value: subject, child: Text(subject)),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedSubjectFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _subjectSortBy,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sort By',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Teacher Name',
                      child: Text('Teacher Name'),
                    ),
                    DropdownMenuItem(
                      value: 'Subject Name',
                      child: Text('Subject Name'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _subjectSortBy = value ?? 'Teacher Name';
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _subjectSortAscending
                    ? 'Ascending Order'
                    : 'Descending Order',
                onPressed: () {
                  setState(() {
                    _subjectSortAscending = !_subjectSortAscending;
                  });
                },
                icon: Icon(
                  _subjectSortAscending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _resetButton(
            onPressed: () {
              setState(() {
                _subjectSearchController.clear();
                _selectedSubjectTeacherFilter = 'All';
                _selectedSubjectFilter = 'All';
                _subjectSortBy = 'Teacher Name';
                _subjectSortAscending = true;
              });
            },
          ),

          const SizedBox(height: 16),

          _resultsCount(filteredAllocations.length, _subjectAllocations.length),

          const SizedBox(height: 12),

          if (filteredAllocations.isEmpty)
            _buildSubjectEmptyState()
          else
            ...filteredAllocations.map((allocation) {
              final index = _subjectAllocations.indexOf(allocation);
              return _buildSubjectAllocationCard(allocation, index);
            }),
        ],
      ),
    );
  }

  // =====================================================
  // STUDENT → CLASS ALLOCATION
  // =====================================================

  Widget _buildStudentClassAllocationSection() {
    final searchText = _studentSearchController.text.trim().toLowerCase();

    final filteredAllocations = _studentAllocations.where((allocation) {
      final name = allocation['studentName'].toString().toLowerCase();
      final studentId = allocation['studentId'].toString().toLowerCase();
      final rollNumber = allocation['rollNumber'].toString().toLowerCase();
      final className = allocation['class'].toString().toLowerCase();
      final section = allocation['section'].toString().toLowerCase();

      final matchesSearch =
          searchText.isEmpty ||
          name.contains(searchText) ||
          studentId.contains(searchText) ||
          rollNumber.contains(searchText) ||
          className.contains(searchText) ||
          section.contains(searchText);

      final matchesClass =
          _selectedStudentClassFilter == 'All' ||
          allocation['class'] == _selectedStudentClassFilter;

      final matchesSection =
          _selectedStudentSectionFilter == 'All' ||
          allocation['section'] == _selectedStudentSectionFilter;

      return matchesSearch && matchesClass && matchesSection;
    }).toList();

    filteredAllocations.sort((a, b) {
      String firstValue;
      String secondValue;

      if (_studentSortBy == 'Student Name') {
        firstValue = a['studentName'].toString().toLowerCase();
        secondValue = b['studentName'].toString().toLowerCase();
      } else if (_studentSortBy == 'Class Name') {
        firstValue = a['class'].toString().toLowerCase();
        secondValue = b['class'].toString().toLowerCase();
      } else {
        firstValue = a['rollNumber'].toString().toLowerCase();
        secondValue = b['rollNumber'].toString().toLowerCase();
      }

      final comparison = firstValue.compareTo(secondValue);
      return _studentSortAscending ? comparison : -comparison;
    });

    final assignedStudents = _studentAllocations
        .map((item) => item['studentId'])
        .toSet()
        .length;

    final assignedClasses = _studentAllocations
        .map((item) => item['class'])
        .toSet()
        .length;

    final assignedSections = _studentAllocations
        .map((item) => item['section'])
        .toSet()
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading('Student → Class Allocation'),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Allocations',
                  value: _studentAllocations.length.toString(),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Assigned Students',
                  value: assignedStudents.toString(),
                  icon: Icons.people_outline,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Assigned Classes',
                  value: assignedClasses.toString(),
                  icon: Icons.class_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Sections',
                  value: assignedSections.toString(),
                  icon: Icons.category_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showStudentAllocationDialog(),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('New Student Allocation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeading('Student Allocation Records'),
          const SizedBox(height: 12),

          TextField(
            controller: _studentSearchController,
            onChanged: (_) => setState(() {}),
            decoration: _searchDecoration(
              hint: 'Search name, Student ID or Roll Number...',
              controller: _studentSearchController,
            ),
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _selectedStudentClassFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Class',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Classes')),
              ..._classes.map(
                (className) =>
                    DropdownMenuItem(value: className, child: Text(className)),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedStudentClassFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedStudentSectionFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Filter by Section',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All Sections')),
              DropdownMenuItem(value: 'A', child: Text('Section A')),
              DropdownMenuItem(value: 'B', child: Text('Section B')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedStudentSectionFilter = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _studentSortBy,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sort By',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Student Name',
                      child: Text('Student Name'),
                    ),
                    DropdownMenuItem(
                      value: 'Class Name',
                      child: Text('Class Name'),
                    ),
                    DropdownMenuItem(
                      value: 'Roll Number',
                      child: Text('Roll Number'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _studentSortBy = value ?? 'Student Name';
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _studentSortAscending
                    ? 'Ascending Order'
                    : 'Descending Order',
                onPressed: () {
                  setState(() {
                    _studentSortAscending = !_studentSortAscending;
                  });
                },
                icon: Icon(
                  _studentSortAscending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _resetButton(
            onPressed: () {
              setState(() {
                _studentSearchController.clear();
                _selectedStudentClassFilter = 'All';
                _selectedStudentSectionFilter = 'All';
                _studentSortBy = 'Student Name';
                _studentSortAscending = true;
              });
            },
          ),

          const SizedBox(height: 16),

          _resultsCount(filteredAllocations.length, _studentAllocations.length),

          const SizedBox(height: 12),

          if (filteredAllocations.isEmpty)
            _buildStudentEmptyState()
          else
            ...filteredAllocations.map((allocation) {
              final index = _studentAllocations.indexOf(allocation);
              return _buildStudentAllocationCard(allocation, index);
            }),
        ],
      ),
    );
  }

  // =====================================================
  // STUDENT ALLOCATION CARD
  // =====================================================

  Widget _buildStudentAllocationCard(
    Map<String, dynamic> allocation,
    int index,
  ) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.person, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        allocation['studentName'].toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        allocation['studentId'].toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'details') {
                      _showStudentAllocationDetails(index);
                    } else if (value == 'edit') {
                      _showStudentAllocationDialog(allocationIndex: index);
                    } else if (value == 'remove') {
                      _confirmRemoveStudentAllocation(index);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined),
                          SizedBox(width: 10),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 10),
                          Text('Edit / Transfer Class'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Remove Allocation'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Divider(height: 22),

            _buildDetailRow('Roll Number', allocation['rollNumber'].toString()),
            const SizedBox(height: 12),

            _buildDetailRow('Assigned Class', allocation['class'].toString()),
            const SizedBox(height: 12),

            _buildDetailRow('Section', 'Section ${allocation['section']}'),
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Class Assigned',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // NEW / EDIT STUDENT ALLOCATION DIALOG
  // =====================================================

  Future<void> _showStudentAllocationDialog({int? allocationIndex}) async {
    final existing = allocationIndex == null
        ? null
        : _studentAllocations[allocationIndex];

    String? selectedStudentId = existing?['studentId'];
    String? selectedClass = existing?['class'];
    String? selectedSection = existing?['section'];

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            final selectedStudent = _students.firstWhere(
              (student) => student['studentId'] == selectedStudentId,
              orElse: () => {},
            );

            return AlertDialog(
              title: Text(
                existing == null
                    ? 'New Student-Class Allocation'
                    : 'Edit / Transfer Student',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Student',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      value: selectedStudentId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose student',
                      ),
                      items: _students.map((student) {
                        return DropdownMenuItem(
                          value: student['studentId'],
                          child: Text(
                            '${student['name']} (${student['rollNumber']})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedStudentId = value;
                        });
                      },
                    ),

                    if (selectedStudent.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Student ID: ${selectedStudent['studentId']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    const Text(
                      'Select Class',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      value: selectedClass,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose class',
                      ),
                      items: _classes.map((className) {
                        return DropdownMenuItem(
                          value: className,
                          child: Text(
                            className,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedClass = value;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Select Section',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      value: selectedSection,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose section',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'A', child: Text('Section A')),
                        DropdownMenuItem(value: 'B', child: Text('Section B')),
                      ],
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedSection = value;
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    Text(
                      existing == null
                          ? 'A student can have only one active class allocation.'
                          : 'Changing the class will transfer this student '
                                'from the current class to the selected class.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedStudentId == null ||
                        selectedClass == null ||
                        selectedSection == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select student, class and section.',
                          ),
                        ),
                      );
                      return;
                    }

                    final student = _students.firstWhere(
                      (item) => item['studentId'] == selectedStudentId,
                    );

                    Navigator.pop(dialogContext, {
                      'studentName': student['name'],
                      'studentId': student['studentId'],
                      'rollNumber': student['rollNumber'],
                      'class': selectedClass,
                      'section': selectedSection,
                    });
                  },
                  child: Text(existing == null ? 'Assign Student' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    // DUPLICATE / ALREADY ASSIGNED VALIDATION
    final existingAllocation = _studentAllocations.asMap().entries.where((
      entry,
    ) {
      if (entry.key == allocationIndex) return false;
      return entry.value['studentId'] == result['studentId'];
    }).toList();

    if (existingAllocation.isNotEmpty) {
      final current = existingAllocation.first.value;

      if (current['class'] == result['class'] &&
          current['section'] == result['section']) {
        _showMessage(
          'This student is already assigned to this class and section.',
        );
      } else {
        _showMessage(
          'This student already has an active class allocation. '
          'Use Edit / Transfer Class to change it.',
        );
      }
      return;
    }

    setState(() {
      if (allocationIndex == null) {
        _studentAllocations.add(result);
      } else {
        _studentAllocations[allocationIndex] = result;
      }
    });

    _showMessage(
      allocationIndex == null
          ? 'Student assigned to class successfully.'
          : 'Student allocation updated successfully.',
    );
  }

  // =====================================================
  // STUDENT ALLOCATION DETAILS
  // =====================================================

  void _showStudentAllocationDetails(int index) {
    final allocation = _studentAllocations[index];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Student Allocation Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(
                'Student Name',
                allocation['studentName'].toString(),
              ),
              const SizedBox(height: 14),
              _buildDetailRow('Student ID', allocation['studentId'].toString()),
              const SizedBox(height: 14),
              _buildDetailRow(
                'Roll Number',
                allocation['rollNumber'].toString(),
              ),
              const SizedBox(height: 14),
              _buildDetailRow('Assigned Class', allocation['class'].toString()),
              const SizedBox(height: 14),
              _buildDetailRow('Section', 'Section ${allocation['section']}'),
              const SizedBox(height: 14),
              _buildDetailRow('Allocation Type', 'Student-Class'),
              const SizedBox(height: 14),
              _buildDetailRow('Status', 'Active (Mock)'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showStudentAllocationDialog(allocationIndex: index);
            },
            child: const Text('Edit / Transfer'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // REMOVE STUDENT ALLOCATION
  // =====================================================

  Future<void> _confirmRemoveStudentAllocation(int index) async {
    final allocation = _studentAllocations[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Student Allocation?'),
        content: Text(
          'Remove ${allocation['studentName']} from '
          '${allocation['class']} - Section ${allocation['section']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _studentAllocations.removeAt(index);
      });
      _showMessage('Student allocation removed.');
    }
  }

  // =====================================================
  // SUBJECT ALLOCATION CARD
  // =====================================================

  Widget _buildSubjectAllocationCard(
    Map<String, dynamic> allocation,
    int index,
  ) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.person, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    allocation['teacher'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'details') {
                      _showSubjectAllocationDetails(index);
                    } else if (value == 'edit') {
                      _showSubjectAllocationDialog(allocationIndex: index);
                    } else if (value == 'remove') {
                      _confirmRemoveSubjectAllocation(index);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined),
                          SizedBox(width: 10),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 10),
                          Text('Edit Allocation'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Remove Allocation'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  size: 19,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    allocation['subject'].toString(),
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Subject Assigned',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // NEW / EDIT SUBJECT ALLOCATION DIALOG
  // =====================================================

  Future<void> _showSubjectAllocationDialog({int? allocationIndex}) async {
    final existing = allocationIndex == null
        ? null
        : _subjectAllocations[allocationIndex];

    String? selectedTeacher = existing?['teacher'];
    String? selectedSubject = existing?['subject'];

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? 'New Teacher-Subject Allocation'
                    : 'Edit Subject Allocation',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Teacher',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedTeacher,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose teacher',
                      ),
                      items: _teachers.map((teacher) {
                        return DropdownMenuItem(
                          value: teacher,
                          child: Text(teacher),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedTeacher = value;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Select Subject',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedSubject,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose subject',
                      ),
                      items: _subjects.map((subject) {
                        return DropdownMenuItem(
                          value: subject,
                          child: Text(subject),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedSubject = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'A teacher can be assigned multiple different subjects.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedTeacher == null || selectedSubject == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select both teacher and subject.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'teacher': selectedTeacher,
                      'subject': selectedSubject,
                    });
                  },
                  child: Text(existing == null ? 'Assign' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    final duplicate = _subjectAllocations.asMap().entries.any((entry) {
      if (entry.key == allocationIndex) return false;

      return entry.value['teacher'] == result['teacher'] &&
          entry.value['subject'] == result['subject'];
    });

    if (duplicate) {
      _showMessage('This subject is already assigned to this teacher.');
      return;
    }

    setState(() {
      if (allocationIndex == null) {
        _subjectAllocations.add(result);
      } else {
        _subjectAllocations[allocationIndex] = result;
      }
    });

    _showMessage(
      allocationIndex == null
          ? 'Subject assigned successfully.'
          : 'Subject allocation updated successfully.',
    );
  }

  // =====================================================
  // SUBJECT ALLOCATION DETAILS
  // =====================================================

  void _showSubjectAllocationDetails(int index) {
    final allocation = _subjectAllocations[index];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Subject Allocation Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Teacher Name', allocation['teacher'].toString()),
            const SizedBox(height: 14),
            _buildDetailRow(
              'Assigned Subject',
              allocation['subject'].toString(),
            ),
            const SizedBox(height: 14),
            _buildDetailRow('Allocation Type', 'Teacher-Subject'),
            const SizedBox(height: 14),
            _buildDetailRow('Status', 'Active (Mock)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showSubjectAllocationDialog(allocationIndex: index);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // REMOVE SUBJECT ALLOCATION
  // =====================================================

  Future<void> _confirmRemoveSubjectAllocation(int index) async {
    final allocation = _subjectAllocations[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Subject Allocation?'),
        content: Text(
          'Remove ${allocation['subject']} from ${allocation['teacher']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _subjectAllocations.removeAt(index);
      });
      _showMessage('Subject allocation removed.');
    }
  }

  // =====================================================
  // TEACHER-CLASS ALLOCATION CARD
  // =====================================================

  Widget _buildAllocationCard(Map<String, dynamic> allocation, int index) {
    final isClassTeacher = allocation['isClassTeacher'] == true;

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.person, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    allocation['teacher'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'details') {
                      _showAllocationDetails(index);
                    } else if (value == 'edit') {
                      _showAllocationDialog(allocationIndex: index);
                    } else if (value == 'remove') {
                      _confirmRemoveAllocation(index);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined),
                          SizedBox(width: 10),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 10),
                          Text('Edit Allocation'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Remove Allocation'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(
                  Icons.class_outlined,
                  size: 19,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    allocation['class'].toString(),
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isClassTeacher
                      ? Colors.green.withValues(alpha: 0.1)
                      : AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isClassTeacher ? 'Class Teacher' : 'Other Teacher',
                  style: TextStyle(
                    color: isClassTeacher ? Colors.green : AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // NEW / EDIT TEACHER-CLASS ALLOCATION
  // =====================================================

  Future<void> _showAllocationDialog({int? allocationIndex}) async {
    final existing = allocationIndex == null
        ? null
        : _allocations[allocationIndex];

    String? selectedTeacher = existing?['teacher'];
    String? selectedClass = existing?['class'];
    bool isClassTeacher = existing?['isClassTeacher'] ?? false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? 'New Teacher-Class Allocation'
                    : 'Edit Allocation',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Teacher',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedTeacher,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose teacher',
                      ),
                      items: _teachers.map((teacher) {
                        return DropdownMenuItem(
                          value: teacher,
                          child: Text(teacher),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedTeacher = value;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Select Class',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedClass,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Choose class',
                      ),
                      items: _classes.map((className) {
                        return DropdownMenuItem(
                          value: className,
                          child: Text(className),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedClass = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isClassTeacher,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Designate as Class Teacher',
                        style: TextStyle(fontSize: 14),
                      ),
                      onChanged: (value) {
                        dialogSetState(() {
                          isClassTeacher = value ?? false;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedTeacher == null || selectedClass == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select both teacher and class.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'teacher': selectedTeacher,
                      'class': selectedClass,
                      'isClassTeacher': isClassTeacher,
                    });
                  },
                  child: Text(existing == null ? 'Assign' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    final duplicate = _allocations.asMap().entries.any((entry) {
      if (entry.key == allocationIndex) return false;

      return entry.value['teacher'] == result['teacher'] &&
          entry.value['class'] == result['class'];
    });

    if (duplicate) {
      _showMessage('This teacher is already assigned to this class.');
      return;
    }

    if (result['isClassTeacher'] == true) {
      final classTeacherExists = _allocations.asMap().entries.any((entry) {
        if (entry.key == allocationIndex) return false;

        return entry.value['class'] == result['class'] &&
            entry.value['isClassTeacher'] == true;
      });

      if (classTeacherExists) {
        _showMessage('This class already has a designated Class Teacher.');
        return;
      }
    }

    setState(() {
      if (allocationIndex == null) {
        _allocations.add(result);
      } else {
        _allocations[allocationIndex] = result;
      }
    });

    _showMessage(
      allocationIndex == null
          ? 'Teacher assigned successfully.'
          : 'Allocation updated successfully.',
    );
  }

  // =====================================================
  // TEACHER-CLASS DETAILS
  // =====================================================

  void _showAllocationDetails(int index) {
    final allocation = _allocations[index];

    final teacher = allocation['teacher'];
    final className = allocation['class'];
    final isClassTeacher = allocation['isClassTeacher'] == true;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Allocation Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Teacher Name', teacher.toString()),
            const SizedBox(height: 14),
            _buildDetailRow('Assigned Class', className.toString()),
            const SizedBox(height: 14),
            _buildDetailRow(
              'Allocation Role',
              isClassTeacher ? 'Class Teacher' : 'Other Teacher',
            ),
            const SizedBox(height: 14),
            _buildDetailRow('Status', 'Active (Mock)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showAllocationDialog(allocationIndex: index);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // REMOVE TEACHER-CLASS ALLOCATION
  // =====================================================

  Future<void> _confirmRemoveAllocation(int index) async {
    final allocation = _allocations[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Allocation?'),
        content: Text(
          'Remove ${allocation['teacher']} from ${allocation['class']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _allocations.removeAt(index);
      });
      _showMessage('Allocation removed.');
    }
  }

  // =====================================================
  // COMMON SUMMARY CARD
  // =====================================================

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      color: AppTheme.surface,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: AppTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // DETAIL ROW
  // =====================================================

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // COMMON SEARCH DECORATION
  // =====================================================

  InputDecoration _searchDecoration({
    required String hint,
    required TextEditingController controller,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: controller.text.isNotEmpty
          ? IconButton(
              onPressed: () {
                controller.clear();
                setState(() {});
              },
              icon: const Icon(Icons.close),
            )
          : null,
      filled: true,
      fillColor: AppTheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  // =====================================================
  // RESET BUTTON
  // =====================================================

  Widget _resetButton({required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.refresh),
        label: const Text('Reset Filters & Sorting'),
      ),
    );
  }

  // =====================================================
  // RESULTS COUNT
  // =====================================================

  Widget _resultsCount(int filtered, int total) {
    return Text(
      'Showing $filtered of $total allocations',
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // =====================================================
  // EMPTY STATES
  // =====================================================

  Widget _buildEmptyState() {
    return _buildEmptyCard(
      icon: Icons.assignment_outlined,
      title: 'No Allocations Found',
      description: 'Create a new allocation to assign a teacher to a class.',
    );
  }

  Widget _buildSubjectEmptyState() {
    return _buildEmptyCard(
      icon: Icons.menu_book_outlined,
      title: 'No Subject Allocations Found',
      description: 'Create a new allocation to assign a subject to a teacher.',
    );
  }

  Widget _buildStudentEmptyState() {
    return _buildEmptyCard(
      icon: Icons.groups_outlined,
      title: 'No Student Allocations Found',
      description:
          'Assign a student to a class to see allocation records here.',
    );
  }

  Widget _buildEmptyCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppTheme.textSecondary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SECTION HEADING
  // =====================================================

  Widget _buildSectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
      ),
    );
  }

  // =====================================================
  // COMMON MESSAGE
  // =====================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
