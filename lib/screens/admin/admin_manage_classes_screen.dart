import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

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
  final _searchController = TextEditingController();

  String _classStatus = 'Active';

  String _selectedStatusFilter = 'All';
  String _selectedSectionFilter = 'All';
  String _selectedAcademicYearFilter = 'All';

  String _tempStatusFilter = 'All';
  String _tempSectionFilter = 'All';
  String _tempAcademicYearFilter = 'All';

  Set<String> _selectedClassCodes = {};

  String _classSortBy = 'Class Name';
  bool _sortAscending = true;
  String _classGroupBy = 'None';

  final List<Map<String, String>> _mockClasses = [
    {
      'class_name': 'Class 1',
      'class_code': '01',
      'section': 'A',
      'academic_year': '2026-2027',
      'status': 'Active',
      'student_count': '32',
      'capacity': '40',
      'room_number': 'Room 01',
    },
    {
      'class_name': 'Class 2',
      'class_code': '02',
      'section': 'A',
      'academic_year': '2026-2027',
      'status': 'Active',
      'student_count': '28',
      'capacity': '35',
      'room_number': 'Room 02',
    },
    {
      'class_name': 'Class 3',
      'class_code': '03',
      'section': 'B',
      'academic_year': '2026-2027',
      'status': 'Inactive',
      'student_count': '25',
      'capacity': '30',
      'room_number': 'Room 03',
    },
    {
      'class_name': 'Class 4',
      'class_code': '04',
      'section': 'A',
      'academic_year': '2026-2027',
      'status': 'Active',
      'student_count': '40',
      'capacity': '40',
      'room_number': 'Room 04',
    },
    {
      'class_name': 'Class 5',
      'class_code': '05',
      'section': 'B',
      'academic_year': '2026-2027',
      'status': 'Active',
      'student_count': '18',
      'capacity': '30',
      'room_number': 'Room 05',
    },
  ];

  @override
  void dispose() {
    _classNameController.dispose();
    _classCodeController.dispose();
    _sectionController.dispose();
    _academicYearController.dispose();
    _roomNumberController.dispose();
    _capacityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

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
          setState(() => _selectedIndex = index);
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

  // ADD CLASS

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
              label: 'Student Capacity',
              hint: 'e.g. 40',
              icon: Icons.groups_outlined,
              keyboardType: TextInputType.number,
              required: false,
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
                  setState(() => _classStatus = value);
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

  // ALL CLASSES: SEARCH AND FILTERS

  Widget _buildAllClassesSection() {
    final searchQuery = _searchController.text.trim().toLowerCase();

    final filteredClasses = _mockClasses.where((classData) {
      final className = (classData['class_name'] ?? '').toLowerCase();
      final classCode = (classData['class_code'] ?? '').toLowerCase();

      final matchesSearch =
          className.contains(searchQuery) || classCode.contains(searchQuery);

      final matchesStatus =
          _selectedStatusFilter == 'All' ||
          classData['status'] == _selectedStatusFilter;

      final matchesSection =
          _selectedSectionFilter == 'All' ||
          classData['section'] == _selectedSectionFilter;

      final matchesAcademicYear =
          _selectedAcademicYearFilter == 'All' ||
          classData['academic_year'] == _selectedAcademicYearFilter;

      return matchesSearch &&
          matchesStatus &&
          matchesSection &&
          matchesAcademicYear;
    }).toList();

    final hasActiveFilters =
        _selectedStatusFilter != 'All' ||
        _selectedSectionFilter != 'All' ||
        _selectedAcademicYearFilter != 'All';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading(
            'All Classes',
            'View and manage all available classes.',
            Icons.list_alt_outlined,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search by class name or code...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: 'Filter Classes',
                onPressed: _showFilterBottomSheet,
                icon: const Icon(Icons.filter_list),
                style: IconButton.styleFrom(
                  backgroundColor: hasActiveFilters
                      ? AppTheme.primary.withValues(alpha: 0.1)
                      : AppTheme.surface,
                  foregroundColor: hasActiveFilters
                      ? AppTheme.primary
                      : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_selectedStatusFilter != 'All')
                  _buildActiveFilterChip(
                    'Status: $_selectedStatusFilter',
                    () => setState(() => _selectedStatusFilter = 'All'),
                  ),
                if (_selectedSectionFilter != 'All')
                  _buildActiveFilterChip(
                    'Section: $_selectedSectionFilter',
                    () => setState(() => _selectedSectionFilter = 'All'),
                  ),
                if (_selectedAcademicYearFilter != 'All')
                  _buildActiveFilterChip(
                    'Year: $_selectedAcademicYearFilter',
                    () => setState(() => _selectedAcademicYearFilter = 'All'),
                  ),
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Total Classes: ${filteredClasses.length}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredClasses.isEmpty
                ? const Center(child: Text('No classes found.'))
                : ListView.separated(
                    itemCount: filteredClasses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final classData = filteredClasses[index];

                      return Card(
                        color: AppTheme.surface,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () => _showClassDetails(classData),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primary.withValues(
                              alpha: 0.1,
                            ),
                            child: const Icon(
                              Icons.school_outlined,
                              color: AppTheme.primary,
                            ),
                          ),
                          title: Text(
                            classData['class_name'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Code: ${classData['class_code']}'
                                  ' | Section: ${classData['section']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Academic Year: '
                                  '${classData['academic_year']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildCapacityIndicator(classData),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildStatusBadge(
                                classData['status'] ?? 'Inactive',
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right,
                                color: AppTheme.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // CAPACITY INDICATOR

  Widget _buildCapacityIndicator(Map<String, String> classData) {
    final studentCount = int.tryParse(classData['student_count'] ?? '0') ?? 0;
    final capacity = int.tryParse(classData['capacity'] ?? '');

    if (capacity == null || capacity <= 0) {
      return Text(
        'Students: $studentCount | Capacity: Not set',
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    final isFull = studentCount >= capacity;
    final percentage = (studentCount / capacity).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Students: $studentCount / $capacity',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isFull ? Colors.red : AppTheme.textSecondary,
                ),
              ),
            ),
            if (isFull)
              const Text(
                'Full',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 6,
            backgroundColor: AppTheme.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              isFull ? Colors.red : AppTheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final isActive = status == 'Active';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isActive ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  // FILTER BOTTOM SHEET

  void _showFilterBottomSheet() {
    _tempStatusFilter = _selectedStatusFilter;
    _tempSectionFilter = _selectedSectionFilter;
    _tempAcademicYearFilter = _selectedAcademicYearFilter;

    final sections =
        _mockClasses.map((item) => item['section']!).toSet().toList()..sort();

    final academicYears =
        _mockClasses.map((item) => item['academic_year']!).toSet().toList()
          ..sort();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Filter Classes',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildFilterDropdown(
                        label: 'Status',
                        value: _tempStatusFilter,
                        options: const ['All', 'Active', 'Inactive'],
                        onChanged: (value) {
                          setSheetState(() => _tempStatusFilter = value!);
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildFilterDropdown(
                        label: 'Section',
                        value: _tempSectionFilter,
                        options: ['All', ...sections],
                        onChanged: (value) {
                          setSheetState(() => _tempSectionFilter = value!);
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildFilterDropdown(
                        label: 'Academic Year',
                        value: _tempAcademicYearFilter,
                        options: ['All', ...academicYears],
                        onChanged: (value) {
                          setSheetState(() => _tempAcademicYearFilter = value!);
                        },
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setSheetState(() {
                                  _tempStatusFilter = 'All';
                                  _tempSectionFilter = 'All';
                                  _tempAcademicYearFilter = 'All';
                                });
                              },
                              child: const Text('Reset Filters'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedStatusFilter = _tempStatusFilter;
                                  _selectedSectionFilter = _tempSectionFilter;
                                  _selectedAcademicYearFilter =
                                      _tempAcademicYearFilter;
                                });
                                Navigator.pop(sheetContext);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Apply Filters'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppTheme.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: options.map((option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option == 'All' ? 'All $label' : option),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onDeleted) {
    return Chip(
      label: Text(label),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDeleted,
      backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
      labelStyle: const TextStyle(
        color: AppTheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = 'All';
      _selectedSectionFilter = 'All';
      _selectedAcademicYearFilter = 'All';
    });
  }

  // CLASS DETAILS, EDIT CLASS, STATUS ACTIONS
  // PART 2 CONTINUES BELOW

  // CLASS DETAILS

  void _showClassDetails(Map<String, String> classData) {
    final students = int.tryParse(classData['student_count'] ?? '0') ?? 0;
    final capacity = int.tryParse(classData['capacity'] ?? '');

    final availableSeats = capacity == null
        ? null
        : (capacity - students).clamp(0, capacity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Class Details',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: AppTheme.primary.withValues(
                            alpha: 0.1,
                          ),
                          child: const Icon(
                            Icons.school,
                            size: 32,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          classData['class_name'] ?? '',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: _buildStatusBadge(
                          classData['status'] ?? 'Inactive',
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildDetailRow(
                        'Class Code',
                        classData['class_code'] ?? '',
                      ),
                      _buildDetailRow('Section', classData['section'] ?? ''),
                      _buildDetailRow(
                        'Academic Year',
                        classData['academic_year'] ?? '',
                      ),
                      _buildDetailRow(
                        'Room Number',
                        classData['room_number'] ?? 'Not set',
                      ),
                      _buildDetailRow('Enrolled Students', students.toString()),
                      _buildDetailRow(
                        'Capacity',
                        capacity?.toString() ?? 'Not set',
                      ),
                      _buildDetailRow(
                        'Available Seats',
                        availableSeats?.toString() ?? 'Not set',
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showEditClassDialog(classData);
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit Class'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _confirmToggleClassStatus(classData);
                          },
                          icon: Icon(
                            classData['status'] == 'Active'
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                          ),
                          label: Text(
                            classData['status'] == 'Active'
                                ? 'Deactivate Class'
                                : 'Activate Class',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: classData['status'] == 'Active'
                                ? Colors.red
                                : Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EDIT CLASS

  void _showEditClassDialog(Map<String, String> classData) {
    final editNameController = TextEditingController(
      text: classData['class_name'],
    );
    final editCodeController = TextEditingController(
      text: classData['class_code'],
    );
    final editSectionController = TextEditingController(
      text: classData['section'],
    );
    final editYearController = TextEditingController(
      text: classData['academic_year'],
    );
    final editRoomController = TextEditingController(
      text: classData['room_number'],
    );
    final editCapacityController = TextEditingController(
      text: classData['capacity'],
    );

    final editFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('Edit Class'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: editFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEditTextField(editNameController, 'Class Name'),
                    _buildEditTextField(editCodeController, 'Class Code'),
                    _buildEditTextField(editSectionController, 'Section'),
                    _buildEditTextField(editYearController, 'Academic Year'),
                    _buildEditTextField(
                      editRoomController,
                      'Room Number',
                      required: false,
                    ),
                    _buildEditTextField(
                      editCapacityController,
                      'Capacity',
                      keyboardType: TextInputType.number,
                      required: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!editFormKey.currentState!.validate()) {
                  return;
                }

                final newCode = editCodeController.text.trim();

                final duplicateCode = _mockClasses.any(
                  (item) =>
                      item['class_code'] == newCode &&
                      item['class_code'] != classData['class_code'],
                );

                if (duplicateCode) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('This class code already exists.'),
                    ),
                  );
                  return;
                }

                final students =
                    int.tryParse(classData['student_count'] ?? '0') ?? 0;

                final capacityText = editCapacityController.text.trim();

                final newCapacity = int.tryParse(capacityText);

                if (capacityText.isNotEmpty &&
                    (newCapacity == null || newCapacity <= 0)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Capacity must be greater than zero.'),
                    ),
                  );
                  return;
                }

                if (newCapacity != null && newCapacity < students) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Capacity cannot be less than '
                        '$students enrolled students.',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  classData['class_name'] = editNameController.text.trim();
                  classData['class_code'] = newCode;
                  classData['section'] = editSectionController.text.trim();
                  classData['academic_year'] = editYearController.text.trim();
                  classData['room_number'] = editRoomController.text.trim();
                  classData['capacity'] = capacityText;
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Class updated successfully.')),
                );
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    ).then((_) {
      editNameController.dispose();
      editCodeController.dispose();
      editSectionController.dispose();
      editYearController.dispose();
      editRoomController.dispose();
      editCapacityController.dispose();
    });
  }

  Widget _buildEditTextField(
    TextEditingController controller,
    String label, {
    bool required = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label is required';
          }
          return null;
        },
      ),
    );
  }

  // ACTIVATE / DEACTIVATE CLASS

  void _confirmToggleClassStatus(Map<String, String> classData) {
    final currentlyActive = classData['status'] == 'Active';

    final newStatus = currentlyActive ? 'Inactive' : 'Active';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            currentlyActive ? 'Deactivate Class?' : 'Activate Class?',
          ),
          content: Text('Are you sure you want to $newStatus this class?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  classData['status'] = newStatus;
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Class $newStatus successfully.')),
                );
              },
              child: Text(newStatus),
            ),
          ],
        );
      },
    );
  }

  // CLASS MANAGEMENT: FEATURES 1 TO 6

  Widget _buildClassManagementSection() {
    final totalClasses = _mockClasses.length;

    final activeClasses = _mockClasses
        .where((item) => item['status'] == 'Active')
        .length;

    final inactiveClasses = _mockClasses
        .where((item) => item['status'] == 'Inactive')
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading(
            'Class Management',
            'Monitor and organize all school classes.',
            Icons.settings_outlined,
          ),
          const SizedBox(height: 20),

          // FEATURE 1: CLASS OVERVIEW
          _buildOverviewCard(
            title: 'Total Classes',
            value: totalClasses.toString(),
            icon: Icons.school_outlined,
            color: AppTheme.primary,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  title: 'Active Classes',
                  value: activeClasses.toString(),
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildOverviewCard(
                  title: 'Inactive Classes',
                  value: inactiveClasses.toString(),
                  icon: Icons.pause_circle_outline,
                  color: Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // FEATURE 2: CLASS STATUS MANAGEMENT
          _buildSectionHeading(
            'Class Status Management',
            'Review and change individual class status.',
            Icons.toggle_on_outlined,
          ),
          const SizedBox(height: 12),
          ..._mockClasses.map((classData) {
            return Card(
              color: AppTheme.surface,
              child: ListTile(
                title: Text(
                  classData['class_name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Section ${classData['section']} '
                  '| Code ${classData['class_code']}',
                ),
                trailing: Switch(
                  value: classData['status'] == 'Active',
                  activeThumbColor: Colors.green,
                  onChanged: (value) {
                    setState(() {
                      classData['status'] = value ? 'Active' : 'Inactive';
                    });
                  },
                ),
              ),
            );
          }),

          const SizedBox(height: 28),

          // FEATURE 3
          _buildBulkStatusUpdateSection(),

          const SizedBox(height: 28),

          // FEATURE 4
          _buildClassCapacityOverviewSection(),

          const SizedBox(height: 28),

          // FEATURE 5
          _buildFullEmptyClassesSection(),

          const SizedBox(height: 28),

          // FEATURE 6
          _buildClassOrganizationSection(),
        ],
      ),
    );
  }

  // FEATURE 3: BULK STATUS UPDATE

  Widget _buildBulkStatusUpdateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          'Bulk Status Update',
          'Select multiple classes and update their status together.',
          Icons.checklist,
        ),
        const SizedBox(height: 12),
        Card(
          color: AppTheme.surface,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_selectedClassCodes.length} classes selected',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          if (_selectedClassCodes.length ==
                              _mockClasses.length) {
                            _selectedClassCodes.clear();
                          } else {
                            _selectedClassCodes = _mockClasses
                                .map((item) => item['class_code']!)
                                .toSet();
                          }
                        });
                      },
                      child: Text(
                        _selectedClassCodes.length == _mockClasses.length
                            ? 'Deselect All'
                            : 'Select All',
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ..._buildStatusClassList(),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _selectedClassCodes.isEmpty
                            ? null
                            : () => _applyBulkStatusUpdate('Active'),
                        child: const Text('Set Active'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _selectedClassCodes.isEmpty
                            ? null
                            : () => _applyBulkStatusUpdate('Inactive'),
                        child: const Text('Set Inactive'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStatusClassList() {
    return _mockClasses.map((classData) {
      final code = classData['class_code']!;
      final isSelected = _selectedClassCodes.contains(code);

      return CheckboxListTile(
        value: isSelected,
        dense: true,
        title: Text(classData['class_name'] ?? ''),
        subtitle: Text('Current status: ${classData['status']}'),
        activeColor: AppTheme.primary,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedClassCodes.add(code);
            } else {
              _selectedClassCodes.remove(code);
            }
          });
        },
      );
    }).toList();
  }

  void _applyBulkStatusUpdate(String newStatus) {
    final selectedCount = _selectedClassCodes.length;

    if (selectedCount == 0) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Bulk Update'),
          content: Text(
            'Update $selectedCount selected classes to $newStatus?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  for (final classData in _mockClasses) {
                    if (_selectedClassCodes.contains(classData['class_code'])) {
                      classData['status'] = newStatus;
                    }
                  }
                  _selectedClassCodes.clear();
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$selectedCount classes updated to $newStatus.',
                    ),
                  ),
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  // FEATURE 4: CLASS CAPACITY OVERVIEW

  Widget _buildClassCapacityOverviewSection() {
    final totalCapacity = _mockClasses.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['capacity'] ?? '') ?? 0),
    );

    final totalStudents = _mockClasses.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['student_count'] ?? '0') ?? 0),
    );

    final availableSeats = (totalCapacity - totalStudents).clamp(
      0,
      totalCapacity,
    );

    final occupancy = totalCapacity == 0 ? 0.0 : totalStudents / totalCapacity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          'Class Capacity Overview',
          'Monitor student occupancy and available seats.',
          Icons.analytics_outlined,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                title: 'Total Capacity',
                value: totalCapacity.toString(),
                icon: Icons.groups_outlined,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildOverviewCard(
                title: 'Enrolled Students',
                value: totalStudents.toString(),
                icon: Icons.people_outline,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildOverviewCard(
          title: 'Available Seats',
          value: availableSeats.toString(),
          icon: Icons.event_seat_outlined,
          color: Colors.green,
        ),
        const SizedBox(height: 16),
        Card(
          color: AppTheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall Occupancy',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: occupancy.clamp(0.0, 1.0),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: AppTheme.border,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(occupancy * 100).toStringAsFixed(1)}% occupied',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ..._mockClasses.map((classData) {
          final students = int.tryParse(classData['student_count'] ?? '0') ?? 0;
          final capacity = int.tryParse(classData['capacity'] ?? '');

          final percentage = capacity == null || capacity <= 0
              ? 0.0
              : (students / capacity).clamp(0.0, 1.0);

          final isFull =
              capacity != null && capacity > 0 && students >= capacity;

          return Card(
            color: AppTheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          classData['class_name'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        capacity == null
                            ? '$students students'
                            : '$students / $capacity',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: percentage,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: AppTheme.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isFull ? Colors.red : AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    capacity == null
                        ? 'Capacity not set'
                        : isFull
                        ? 'Class is full'
                        : '${capacity - students} seats available',
                    style: TextStyle(
                      fontSize: 12,
                      color: isFull ? Colors.red : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // FEATURE 5: FULL / EMPTY CLASSES

  Widget _buildFullEmptyClassesSection() {
    final fullClasses = _mockClasses.where((item) {
      final students = int.tryParse(item['student_count'] ?? '0') ?? 0;
      final capacity = int.tryParse(item['capacity'] ?? '');

      return capacity != null && capacity > 0 && students >= capacity;
    }).toList();

    final emptyClasses = _mockClasses.where((item) {
      final students = int.tryParse(item['student_count'] ?? '0') ?? 0;

      return students == 0;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          'Full / Empty Classes',
          'Identify classes that have reached capacity or have no students.',
          Icons.info_outline,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                title: 'Full Classes',
                value: fullClasses.length.toString(),
                icon: Icons.people,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildOverviewCard(
                title: 'Empty Classes',
                value: emptyClasses.length.toString(),
                icon: Icons.group_outlined,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Full Classes',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (fullClasses.isEmpty)
          _buildEmptyMessage('No full classes found.')
        else
          ...fullClasses.map(
            (item) => _buildClassStatusCard(item, 'Full', Colors.red),
          ),
        const SizedBox(height: 18),
        const Text(
          'Empty Classes',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (emptyClasses.isEmpty)
          _buildEmptyMessage('No empty classes found.')
        else
          ...emptyClasses.map(
            (item) => _buildClassStatusCard(item, 'Empty', Colors.orange),
          ),
      ],
    );
  }

  Widget _buildClassStatusCard(
    Map<String, String> classData,
    String label,
    Color color,
  ) {
    return Card(
      color: AppTheme.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(
            label == 'Full' ? Icons.people : Icons.group_outlined,
            color: color,
          ),
        ),
        title: Text(
          classData['class_name'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Section ${classData['section']} '
          '| Students: ${classData['student_count']}'
          '${classData['capacity'] != null && classData['capacity']!.isNotEmpty ? ' / ${classData['capacity']}' : ''}',
        ),
        trailing: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(String message) {
    return Card(
      color: AppTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppTheme.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FEATURE 6: CLASS ORGANIZATION - FILTER STYLE

  Widget _buildClassOrganizationSection() {
    final sortedClasses = List<Map<String, String>>.from(_mockClasses);

    sortedClasses.sort((a, b) {
      String value(Map<String, String> item) {
        switch (_classSortBy) {
          case 'Section':
            return item['section'] ?? '';
          case 'Academic Year':
            return item['academic_year'] ?? '';
          default:
            return item['class_name'] ?? '';
        }
      }

      final comparison = value(a).compareTo(value(b));

      return _sortAscending ? comparison : -comparison;
    });

    final Map<String, List<Map<String, String>>> groupedClasses = {};

    for (final item in sortedClasses) {
      String groupName;

      switch (_classGroupBy) {
        case 'Section':
          groupName = 'Section ${item['section']}';
          break;
        case 'Academic Year':
          groupName = item['academic_year'] ?? 'Unknown Year';
          break;
        default:
          groupName = 'All Classes';
      }

      groupedClasses.putIfAbsent(groupName, () => []);
      groupedClasses[groupName]!.add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          'Class Organization',
          'Filter, sort and organize your classes.',
          Icons.filter_alt_outlined,
        ),
        const SizedBox(height: 14),

        // ORGANIZATION FILTER PANEL
        Card(
          color: AppTheme.surface,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Organization Filters',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _classSortBy = 'Class Name';
                          _classGroupBy = 'None';
                          _sortAscending = true;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // SORT BY FILTER
                const Text(
                  'Sort Classes By',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _classSortBy,
                  isExpanded: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.sort),
                    filled: true,
                    fillColor: AppTheme.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Class Name',
                      child: Text('Class Name'),
                    ),
                    DropdownMenuItem(value: 'Section', child: Text('Section')),
                    DropdownMenuItem(
                      value: 'Academic Year',
                      child: Text('Academic Year'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _classSortBy = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                // GROUP BY FILTER
                const Text(
                  'Group Classes By',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _classGroupBy,
                  isExpanded: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.category_outlined),
                    filled: true,
                    fillColor: AppTheme.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'None', child: Text('No Grouping')),
                    DropdownMenuItem(value: 'Section', child: Text('Section')),
                    DropdownMenuItem(
                      value: 'Academic Year',
                      child: Text('Academic Year'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _classGroupBy = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 14),
                const Divider(),

                // SORT ORDER FILTER
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                    color: AppTheme.primary,
                  ),
                  title: const Text(
                    'Ascending Order',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    _sortAscending
                        ? 'A to Z / Lowest to Highest'
                        : 'Z to A / Highest to Lowest',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _sortAscending,
                  activeThumbColor: AppTheme.primary,
                  onChanged: (value) {
                    setState(() {
                      _sortAscending = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        // ORGANIZED CLASS RESULTS
        Row(
          children: [
            const Expanded(
              child: Text(
                'Organized Classes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Text(
              '${sortedClasses.length} Classes',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...groupedClasses.entries.map((entry) {
          return Card(
            color: AppTheme.surface,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(
                Icons.folder_outlined,
                color: AppTheme.primary,
              ),
              title: Text(
                entry.key,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text('${entry.value.length} classes'),
              children: entry.value.map((classData) {
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.school_outlined,
                    color: AppTheme.primary,
                  ),
                  title: Text(classData['class_name'] ?? ''),
                  subtitle: Text(
                    'Section ${classData['section']} '
                    '| ${classData['academic_year']}',
                  ),
                  trailing: _buildStatusBadge(
                    classData['status'] ?? 'Inactive',
                  ),
                  onTap: () => _showClassDetails(classData),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }

  // SAVE NEW CLASS

  void _saveClass() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final classCode = _classCodeController.text.trim();

    final duplicateCode = _mockClasses.any(
      (item) => item['class_code'] == classCode,
    );

    if (duplicateCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This class code already exists.')),
      );
      return;
    }

    final capacityText = _capacityController.text.trim();

    final capacity = int.tryParse(capacityText);

    if (capacityText.isNotEmpty && (capacity == null || capacity <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Capacity must be a number greater than zero.'),
        ),
      );
      return;
    }

    final newClass = <String, String>{
      'class_name': _classNameController.text.trim(),
      'class_code': classCode,
      'section': _sectionController.text.trim(),
      'academic_year': _academicYearController.text.trim(),
      'status': _classStatus,
      'student_count': '0',
      'capacity': capacityText,
      'room_number': _roomNumberController.text.trim(),
    };

    setState(() {
      _mockClasses.add(newClass);
      _selectedIndex = 1;
    });

    _classNameController.clear();
    _classCodeController.clear();
    _sectionController.clear();
    _academicYearController.clear();
    _roomNumberController.clear();
    _capacityController.clear();

    setState(() {
      _classStatus = 'Active';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Class created successfully.')),
    );
  }

  // COMMON TEXT FIELD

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
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppTheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return '$label is required';
        }

        return null;
      },
    );
  }

  // SECTION HEADING

  Widget _buildSectionHeading(String title, String subtitle, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // OVERVIEW CARD

  Widget _buildOverviewCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: AppTheme.surface,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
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
}
