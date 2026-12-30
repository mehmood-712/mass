import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AdminManageCoursesScreen extends StatefulWidget {
  const AdminManageCoursesScreen({super.key});

  @override
  State<AdminManageCoursesScreen> createState() =>
      _AdminManageCoursesScreenState();
}

class _AdminManageCoursesScreenState extends State<AdminManageCoursesScreen>
    with SingleTickerProviderStateMixin {
  static const Color _primary = Color(0xFF002366);
  static const Color _secondary = Color(0xFF0A1D56);
  static const Color _background = Color(0xFFF5F7FB);
  static const Color _border = Color(0xFFE5E9F0);
  static const Color _green = Color(0xFF2E9D65);
  static const Color _red = Color(0xFFE05252);
  static const Color _orange = Color(0xFFE5A12B);
  static const Color _blue = Color(0xFF3985D6);

  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<String> _categories = ['Core', 'Optional', 'Other'];

  final List<String> _availableTeachers = [
    'Muhammad Hamza',
    'Ayesha Siddiqua',
    'Usman Ghani',
    'Fatima Zahra',
    'Bilal Ahmed',
    'Zainab Noor',
  ];

  final List<String> _availableClasses = [
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
  ];

  final List<_Course> _courses = [
    _Course(
      id: 1,
      name: 'Mathematics',
      code: 'MATH-01',
      description: 'Mathematical concepts and problem solving.',
      category: 'Core',
      teachers: ['Usman Ghani'],
      classes: ['Class 1', 'Class 2', 'Class 3'],
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 20),
    ),
    _Course(
      id: 2,
      name: 'English',
      code: 'ENG-01',
      description: 'English language and grammar.',
      category: 'Core',
      teachers: ['Muhammad Hamza'],
      classes: ['Class 1', 'Class 2', 'Class 4'],
      createdAt: DateTime(2026, 12, 2),
      updatedAt: DateTime(2026, 12, 18),
    ),
    _Course(
      id: 3,
      name: 'Urdu',
      code: 'URD-01',
      description: 'Urdu language and literature.',
      category: 'Core',
      teachers: ['Ayesha Siddiqua'],
      classes: ['Class 1', 'Class 2', 'Class 3'],
      createdAt: DateTime(2026, 12, 3),
      updatedAt: DateTime(2026, 12, 19),
    ),
    _Course(
      id: 4,
      name: 'Science',
      code: 'SCI-01',
      description: 'Basic science and scientific concepts.',
      category: 'Core',
      teachers: ['Fatima Zahra'],
      classes: ['Class 3', 'Class 4', 'Class 5'],
      createdAt: DateTime(2026, 12, 4),
      updatedAt: DateTime(2026, 12, 15),
    ),
    _Course(
      id: 5,
      name: 'Islamiat',
      code: 'ISL-01',
      description: 'Islamic studies.',
      category: 'Core',
      teachers: ['Bilal Ahmed'],
      classes: ['Class 1', 'Class 2'],
      createdAt: DateTime(2026, 12, 5),
      updatedAt: DateTime(2026, 12, 12),
    ),
    _Course(
      id: 6,
      name: 'Social Studies',
      code: 'SOC-01',
      description: 'Society, history and geography.',
      category: 'Optional',
      teachers: ['Zainab Noor'],
      classes: ['Class 4', 'Class 5'],
      isActive: false,
      createdAt: DateTime(2026, 12, 6),
      updatedAt: DateTime(2026, 12, 10),
    ),
  ];

  int _nextId = 7;
  int _selectedCourseId = 1;
  int _currentPage = 0;
  int _rowsPerPage = 10;

  String _statusFilter = 'All';
  String _categoryFilter = 'All';
  String _sortOption = 'Newest First';

  int? _editingCourseId;
  String _selectedCategory = 'Core';
  bool _formActive = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<_Course> get _filteredCourses {
    final query = _searchController.text.trim().toLowerCase();

    final result = _courses.where((course) {
      final matchesSearch =
          course.name.toLowerCase().contains(query) ||
          course.code.toLowerCase().contains(query);

      final matchesStatus =
          _statusFilter == 'All' ||
          (_statusFilter == 'Active' && course.isActive) ||
          (_statusFilter == 'Inactive' && !course.isActive);

      final matchesCategory =
          _categoryFilter == 'All' || course.category == _categoryFilter;

      return matchesSearch && matchesStatus && matchesCategory;
    }).toList();

    switch (_sortOption) {
      case 'A-Z':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Z-A':
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Oldest First':
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      default:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return result;
  }

  int get _activeCount => _courses.where((c) => c.isActive).length;

  int get _inactiveCount => _courses.where((c) => !c.isActive).length;

  _Course? get _selectedCourse {
    for (final course in _courses) {
      if (course.id == _selectedCourseId) return course;
    }
    return null;
  }

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? _red : _green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _resetForm() {
    _editingCourseId = null;
    _nameController.clear();
    _codeController.clear();
    _descriptionController.clear();
    _selectedCategory = 'Core';
    _formActive = true;
  }

  void _openAddForm() {
    setState(_resetForm);
    _tabController.animateTo(1);
  }

  void _openEditForm(_Course course) {
    setState(() {
      _editingCourseId = course.id;
      _nameController.text = course.name;
      _codeController.text = course.code;
      _descriptionController.text = course.description;
      _selectedCategory = course.category;
      _formActive = course.isActive;
    });

    _tabController.animateTo(1);
  }

  void _saveCourse() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final code = _codeController.text.trim().toUpperCase();

    final duplicate = _courses.any((course) {
      if (course.id == _editingCourseId) return false;

      return course.name.toLowerCase() == name.toLowerCase() ||
          course.code.toLowerCase() == code.toLowerCase();
    });

    if (duplicate) {
      _showMessage('Course name or course code already exists.', error: true);
      return;
    }

    setState(() {
      if (_editingCourseId == null) {
        _courses.add(
          _Course(
            id: _nextId++,
            name: name,
            code: code,
            description: _descriptionController.text.trim(),
            category: _selectedCategory,
            isActive: _formActive,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        _showMessage('Course added successfully.');
      } else {
        final course = _courses.firstWhere(
          (item) => item.id == _editingCourseId,
        );

        course.name = name;
        course.code = code;
        course.description = _descriptionController.text.trim();
        course.category = _selectedCategory;
        course.isActive = _formActive;
        course.updatedAt = DateTime.now();

        _showMessage('Course updated successfully.');
      }

      _resetForm();
      _currentPage = 0;
    });

    _tabController.animateTo(0);
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _statusFilter = 'All';
      _categoryFilter = 'All';
      _sortOption = 'Newest First';
      _currentPage = 0;
    });
  }

  void _toggleStatus(_Course course) {
    setState(() {
      course.isActive = !course.isActive;
      course.updatedAt = DateTime.now();
    });

    _showMessage(
      course.isActive
          ? '${course.name} activated successfully.'
          : '${course.name} deactivated successfully.',
    );
  }

  Future<void> _confirmDelete(_Course course) async {
    final hasAssignments =
        course.teachers.isNotEmpty || course.classes.isNotEmpty;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Course?'),
          content: Text(
            hasAssignments
                ? '${course.name} has assigned teachers or classes. '
                      'Remove assignments before deleting this course.'
                : 'Are you sure you want to permanently delete '
                      '${course.name} (${course.code})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            if (!hasAssignments)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
          ],
        );
      },
    );

    if (confirmed != true) {
      if (hasAssignments && mounted) {
        _showMessage(
          'Remove teacher and class assignments before deleting.',
          error: true,
        );
      }
      return;
    }

    setState(() {
      _courses.removeWhere((item) => item.id == course.id);

      if (_selectedCourseId == course.id && _courses.isNotEmpty) {
        _selectedCourseId = _courses.first.id;
      }

      _currentPage = 0;
    });

    _showMessage('Course deleted successfully.');
  }

  void _showCourseDetails(_Course course) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(course.name),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detailRow('Course Code', course.code),
                  _detailRow('Category', course.category),
                  _detailRow('Status', course.isActive ? 'Active' : 'Inactive'),
                  _detailRow('Description', course.description),
                  const Divider(height: 24),
                  const Text(
                    'Assigned Teachers',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 7),
                  if (course.teachers.isEmpty)
                    const Text('No teachers assigned.')
                  else
                    ...course.teachers.map(_detailBullet),
                  const SizedBox(height: 15),
                  const Text(
                    'Assigned Classes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 7),
                  if (course.classes.isEmpty)
                    const Text('No classes assigned.')
                  else
                    ...course.classes.map(_detailBullet),
                  const Divider(height: 24),
                  _detailRow(
                    'Total Teachers',
                    course.teachers.length.toString(),
                  ),
                  _detailRow('Total Classes', course.classes.length.toString()),
                  _detailRow('Created', _formatDate(course.createdAt)),
                  _detailRow('Last Updated', _formatDate(course.updatedAt)),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(
                color: _secondary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailBullet(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: _green, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Manage Courses',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllCoursesTab(),
          _buildAddCourseTab(),
          _buildAssignTeachersTab(),
          _buildAssignClassesTab(),
        ],
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        elevation: 12,
        child: SafeArea(
          child: TabBar(
            controller: _tabController,
            indicatorColor: _primary,
            indicatorWeight: 3,
            labelColor: _primary,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 10),
            tabs: const [
              Tab(icon: Icon(Icons.menu_book_outlined), text: 'Courses'),
              Tab(icon: Icon(Icons.add_circle_outline), text: 'Add'),
              Tab(icon: Icon(Icons.people_outline), text: 'Teachers'),
              Tab(icon: Icon(Icons.class_outlined), text: 'Classes'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllCoursesTab() {
    final filtered = _filteredCourses;
    final totalPages = filtered.isEmpty
        ? 1
        : (filtered.length / _rowsPerPage).ceil();

    if (_currentPage >= totalPages) {
      _currentPage = totalPages - 1;
    }

    final start = _currentPage * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, filtered.length).toInt();
    final visible = filtered.sublist(start, end);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 750;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPageHeading(
                    'Courses Overview',
                    'Manage your school subjects and academic courses.',
                  ),
                  const SizedBox(height: 18),
                  _buildStatistics(),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'All Courses',
                          style: TextStyle(
                            color: _secondary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openAddForm,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Course'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildFilters(),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    _buildEmptyState()
                  else if (isWide)
                    _buildDesktopTable(visible)
                  else
                    ...visible.map(_buildCourseCard),
                  const SizedBox(height: 15),
                  if (filtered.isNotEmpty)
                    _buildPagination(filtered.length, totalPages),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPageHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _secondary,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 1;

        final stats = [
          _StatData(
            'Total Courses',
            _courses.length,
            Icons.menu_book,
            _primary,
          ),
          _StatData('Active Courses', _activeCount, Icons.check_circle, _green),
          _StatData(
            'Inactive Courses',
            _inactiveCount,
            Icons.pause_circle,
            _orange,
          ),
        ];

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 95,
          ),
          itemBuilder: (context, index) {
            final stat = stats[index];

            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: stat.color.withValues(alpha: 0.10),
                    child: Icon(stat.icon, color: stat.color),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.value.toString(),
                          style: TextStyle(
                            color: stat.color,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          stat.title,
                          style: const TextStyle(
                            color: _secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() => _currentPage = 0),
            decoration: InputDecoration(
              hintText: 'Search by course name or code...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                    _currentPage = 0;
                  });
                },
                icon: const Icon(Icons.close),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _filterDropdown(
                value: _statusFilter,
                items: const ['All', 'Active', 'Inactive'],
                label: 'Status',
                onChanged: (value) {
                  setState(() {
                    _statusFilter = value!;
                    _currentPage = 0;
                  });
                },
              ),
              _filterDropdown(
                value: _categoryFilter,
                items: ['All', ..._categories],
                label: 'Category',
                onChanged: (value) {
                  setState(() {
                    _categoryFilter = value!;
                    _currentPage = 0;
                  });
                },
              ),
              _filterDropdown(
                value: _sortOption,
                items: const ['Newest First', 'Oldest First', 'A-Z', 'Z-A'],
                label: 'Sort',
                onChanged: (value) {
                  setState(() {
                    _sortOption = value!;
                    _currentPage = 0;
                  });
                },
              ),
              OutlinedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off, size: 17),
                label: const Text('Clear Filters'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> items,
    required String label,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 155,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(item, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDesktopTable(List<_Course> courses) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF0F4FA)),
          columnSpacing: 22,
          columns: const [
            DataColumn(label: Text('Course')),
            DataColumn(label: Text('Code')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Teachers')),
            DataColumn(label: Text('Classes')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: courses.map((course) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 135,
                    child: Text(
                      course.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                DataCell(Text(course.code)),
                DataCell(_categoryBadge(course.category)),
                DataCell(Text(course.teachers.length.toString())),
                DataCell(Text(course.classes.length.toString())),
                DataCell(_statusBadge(course.isActive)),
                DataCell(_courseActions(course)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCourseCard(_Course course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book, color: _primary, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  course.name,
                  style: const TextStyle(
                    color: _secondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              _statusBadge(course.isActive),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Code: ${course.code}',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              _categoryBadge(course.category),
              const SizedBox(width: 10),
              Text(
                '${course.teachers.length} Teachers',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
              const SizedBox(width: 10),
              Text(
                '${course.classes.length} Classes',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
          const Divider(height: 22),
          _courseActions(course),
        ],
      ),
    );
  }

  Widget _courseActions(_Course course) {
    return Wrap(
      spacing: 3,
      children: [
        IconButton(
          tooltip: 'View Details',
          onPressed: () => _showCourseDetails(course),
          icon: const Icon(Icons.visibility_outlined, color: _blue),
        ),
        IconButton(
          tooltip: 'Edit',
          onPressed: () => _openEditForm(course),
          icon: const Icon(Icons.edit_outlined, color: _primary),
        ),
        IconButton(
          tooltip: 'Assign Teachers',
          onPressed: () {
            setState(() => _selectedCourseId = course.id);
            _tabController.animateTo(2);
          },
          icon: const Icon(Icons.people_outline, color: _blue),
        ),
        IconButton(
          tooltip: 'Assign Classes',
          onPressed: () {
            setState(() => _selectedCourseId = course.id);
            _tabController.animateTo(3);
          },
          icon: const Icon(Icons.class_outlined, color: _green),
        ),
        IconButton(
          tooltip: course.isActive ? 'Deactivate' : 'Activate',
          onPressed: () => _toggleStatus(course),
          icon: Icon(
            course.isActive ? Icons.pause_circle_outline : Icons.play_circle,
            color: _orange,
          ),
        ),
        IconButton(
          tooltip: 'Delete',
          onPressed: () => _confirmDelete(course),
          icon: const Icon(Icons.delete_outline, color: _red),
        ),
      ],
    );
  }

  Widget _categoryBadge(String category) {
    final color = category == 'Core'
        ? _blue
        : category == 'Optional'
        ? _orange
        : _secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _statusBadge(bool active) {
    final color = active ? _green : _orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          const Icon(Icons.menu_book_outlined, size: 48, color: Colors.black26),
          const SizedBox(height: 12),
          const Text(
            'No Courses Found',
            style: TextStyle(
              color: _secondary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try changing your search or filters.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 15),
          OutlinedButton(
            onPressed: _clearFilters,
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int totalRecords, int totalPages) {
    final firstRecord = _currentPage * _rowsPerPage + 1;
    final lastRecord = ((_currentPage + 1) * _rowsPerPage)
        .clamp(0, totalRecords)
        .toInt();

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Text(
          'Showing $firstRecord-$lastRecord of $totalRecords',
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Rows:', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 5),
            DropdownButton<int>(
              value: _rowsPerPage,
              items: const [10, 25, 50]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(value.toString()),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _rowsPerPage = value!;
                  _currentPage = 0;
                });
              },
            ),
            IconButton(
              tooltip: 'Previous Page',
              onPressed: _currentPage > 0
                  ? () => setState(() => _currentPage--)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('${_currentPage + 1} / $totalPages'),
            IconButton(
              tooltip: 'Next Page',
              onPressed: _currentPage < totalPages - 1
                  ? () => setState(() => _currentPage++)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddCourseTab() {
    final isEditing = _editingCourseId != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeading(
                isEditing ? 'Edit Course' : 'Add New Course',
                'Enter the course information below.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _formLabel('Course Name'),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                          'e.g. Mathematics',
                          Icons.menu_book_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Course name is required.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 17),
                      _formLabel('Course Code'),
                      TextFormField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: _inputDecoration('e.g. MATH-01', Icons.tag),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Course code is required.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 17),
                      _formLabel('Description'),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: _inputDecoration(
                          'Enter a short course description',
                          Icons.description_outlined,
                        ),
                      ),
                      const SizedBox(height: 17),
                      _formLabel('Course Category'),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: _inputDecoration(
                          'Select category',
                          Icons.category_outlined,
                        ),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategory = value!);
                        },
                      ),
                      const SizedBox(height: 17),
                      _formLabel('Course Status'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _formActive ? 'Active' : 'Inactive',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Inactive courses cannot receive new assignments.',
                          style: TextStyle(fontSize: 11),
                        ),
                        value: _formActive,
                        activeThumbColor: _green,
                        onChanged: (value) {
                          setState(() => _formActive = value);
                        },
                      ),
                      const Divider(height: 25),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _saveCourse,
                            icon: Icon(
                              isEditing ? Icons.save_outlined : Icons.add,
                            ),
                            label: Text(
                              isEditing ? 'Save Changes' : 'Save Course',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(_resetForm);
                              _showMessage('Form cleared.');
                            },
                            icon: const Icon(Icons.clear),
                            label: const Text('Clear Form'),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(_resetForm);
                              _tabController.animateTo(0);
                            },
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          color: _secondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 19),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    );
  }

  Widget _buildAssignTeachersTab() {
    final course = _selectedCourse;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeading(
                'Assign Teachers',
                'Select a course and assign one or more teachers.',
              ),
              const SizedBox(height: 18),
              _buildAssignmentCourseSelector(),
              const SizedBox(height: 15),
              if (course == null)
                _buildEmptyState()
              else ...[
                _buildAssignmentSummary(
                  title: 'Assigned Teachers',
                  count: course.teachers.length,
                  icon: Icons.people,
                ),
                const SizedBox(height: 12),
                _buildTeacherAssignmentList(course),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssignClassesTab() {
    final course = _selectedCourse;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeading(
                'Assign Classes',
                'Select a course and associate it with school classes.',
              ),
              const SizedBox(height: 18),
              _buildAssignmentCourseSelector(),
              const SizedBox(height: 15),
              if (course == null)
                _buildEmptyState()
              else ...[
                _buildAssignmentSummary(
                  title: 'Assigned Classes',
                  count: course.classes.length,
                  icon: Icons.class_,
                ),
                const SizedBox(height: 12),
                _buildClassAssignmentList(course),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssignmentCourseSelector() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: DropdownButtonFormField<int>(
        initialValue: _courses.any((c) => c.id == _selectedCourseId)
            ? _selectedCourseId
            : null,
        decoration: _inputDecoration('Select course', Icons.menu_book_outlined),
        items: _courses
            .map(
              (course) => DropdownMenuItem(
                value: course.id,
                child: Text('${course.name} (${course.code})'),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => _selectedCourseId = value);
          }
        },
      ),
    );
  }

  Widget _buildAssignmentSummary({
    required String title,
    required int count,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: _primary, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            count.toString(),
            style: const TextStyle(
              color: _primary,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherAssignmentList(_Course course) {
    return _buildAssignmentList(
      title: 'Available Teachers',
      subtitle: 'Select teachers to assign to ${course.name}.',
      items: _availableTeachers,
      selectedItems: course.teachers,
      onChanged: (teacher, selected) {
        if (!course.isActive && selected) {
          _showMessage(
            'Activate this course before adding assignments.',
            error: true,
          );
          return;
        }

        setState(() {
          if (selected) {
            if (!course.teachers.contains(teacher)) {
              course.teachers.add(teacher);
            }
          } else {
            course.teachers.remove(teacher);
          }
          course.updatedAt = DateTime.now();
        });

        _showMessage(
          selected ? 'Teacher assigned successfully.' : 'Teacher removed.',
        );
      },
    );
  }

  Widget _buildClassAssignmentList(_Course course) {
    return _buildAssignmentList(
      title: 'Available Classes',
      subtitle: 'Select classes where ${course.name} will be taught.',
      items: _availableClasses,
      selectedItems: course.classes,
      onChanged: (className, selected) {
        if (!course.isActive && selected) {
          _showMessage(
            'Activate this course before adding assignments.',
            error: true,
          );
          return;
        }

        setState(() {
          if (selected) {
            if (!course.classes.contains(className)) {
              course.classes.add(className);
            }
          } else {
            course.classes.remove(className);
          }
          course.updatedAt = DateTime.now();
        });

        _showMessage(
          selected ? 'Class assigned successfully.' : 'Class removed.',
        );
      },
    );
  }

  Widget _buildAssignmentList({
    required String title,
    required String subtitle,
    required List<String> items,
    required List<String> selectedItems,
    required void Function(String, bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _secondary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),
          const Divider(height: 22),
          ...items.map((item) {
            final selected = selectedItems.contains(item);

            return CheckboxListTile(
              value: selected,
              dense: true,
              activeColor: _primary,
              contentPadding: EdgeInsets.zero,
              title: Text(item, style: const TextStyle(fontSize: 13)),
              subtitle: selected
                  ? const Text(
                      'Currently assigned',
                      style: TextStyle(color: _green, fontSize: 10),
                    )
                  : null,
              onChanged: (value) => onChanged(item, value ?? false),
            );
          }),
          const Divider(height: 20),
          Text(
            '${selectedItems.length} selected',
            style: const TextStyle(
              color: _primary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Course {
  final int id;
  String name;
  String code;
  String description;
  String category;
  bool isActive;
  final List<String> teachers;
  final List<String> classes;
  final DateTime createdAt;
  DateTime updatedAt;

  _Course({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.category,
    this.isActive = true,
    List<String>? teachers,
    List<String>? classes,
    required this.createdAt,
    required this.updatedAt,
  }) : teachers = teachers ?? [],
       classes = classes ?? [];
}

class _StatData {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _StatData(this.title, this.value, this.icon, this.color);
}
