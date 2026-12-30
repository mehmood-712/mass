import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/mock_attendance_data.dart';
import '../../features/student/student_provider.dart';
import 'add_student_screen.dart';
import '../student/myProfile/student_profile_screen.dart';

class AdminManageStudentsScreen extends StatefulWidget {
  const AdminManageStudentsScreen({super.key});

  @override
  State<AdminManageStudentsScreen> createState() =>
      _AdminManageStudentsScreenState();
}

class _AdminManageStudentsScreenState extends State<AdminManageStudentsScreen> {
  static const Color navy = Color(0xFF002366);
  static const Color darkBlue = Color(0xFF0A1D56);
  static const Color background = Color(0xFFF4F6FA);

  int _selectedTab = 0;
  int _page = 0;
  int _pageSize = 10;

  final TextEditingController _searchController = TextEditingController();

  String _classFilter = 'All';
  String _sectionFilter = 'All';
  String _genderFilter = 'All';
  String _statusFilter = 'All';
  String _sortBy = 'Name A-Z';

  final Set<String> _selectedStudents = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _changeTab(int index) {
    setState(() {
      _selectedTab = index;
      _page = 0;
    });
  }

  Future<void> _openAddStudent() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddStudentScreen()),
    );

    if (!mounted || result == null) return;

    final provider = context.read<StudentProvider>();

    final name = (result['full_name'] ?? '').toString().trim();
    final father = (result['father_name'] ?? '').toString().trim();
    final admissionClass = (result['initial_admission_class'] ?? '01')
        .toString();
    final year = (result['initial_enrollment_year'] ?? 2026).toString();

    final classNumber = int.tryParse(admissionClass) ?? 1;

    final className = 'Class $classNumber';

    final count = provider.students.length + 1;
    final roll = count.toString().padLeft(3, '0');

    final studentCode =
        'MASS-01-${classNumber.toString().padLeft(2, '0')}-$year-$roll';

    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    final student = MassStudent(
      id: 'LOCAL-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      fatherName: father,
      rollNumber: roll,
      className: className,
      section: 'General',
      studentId: studentCode,
      initials: initials,
    );

    try {
      provider.addStudent(student);

      setState(() {
        _selectedTab = 0;
        _page = 0;
      });

      _message('Student added successfully.');
    } catch (error) {
      _message(error.toString(), error: true);
    }
  }

  void _message(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : navy,
      ),
    );
  }

  List<MassStudent> _filteredStudents(StudentProvider provider) {
    final query = _searchController.text.toLowerCase().trim();

    var result = provider.students.where((student) {
      final matchesSearch =
          student.name.toLowerCase().contains(query) ||
          student.fatherName.toLowerCase().contains(query) ||
          student.studentId.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query);

      final matchesClass =
          _classFilter == 'All' || student.className == _classFilter;

      final matchesSection =
          _sectionFilter == 'All' || student.section == _sectionFilter;

      final matchesStatus =
          _statusFilter == 'All' ||
          (_statusFilter == 'Active' && provider.isStudentActive(student.id)) ||
          (_statusFilter == 'Inactive' &&
              !provider.isStudentActive(student.id));

      return matchesSearch && matchesClass && matchesSection && matchesStatus;
    }).toList();

    switch (_sortBy) {
      case 'Name A-Z':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Name Z-A':
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Admission Number':
        result.sort((a, b) => a.studentId.compareTo(b.studentId));
        break;
      case 'Roll Number':
        result.sort((a, b) => a.rollNumber.compareTo(b.rollNumber));
        break;
    }

    return result;
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _classFilter = 'All';
      _sectionFilter = 'All';
      _genderFilter = 'All';
      _statusFilter = 'All';
      _sortBy = 'Name A-Z';
      _page = 0;
      _selectedStudents.clear();
    });
  }

  Future<void> _viewStudent(MassStudent student) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StudentProfileScreen(student: student)),
    );
  }

  Future<void> _editStudent(MassStudent student) async {
    final nameController = TextEditingController(text: student.name);
    final fatherController = TextEditingController(text: student.fatherName);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Student'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Student Name',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: fatherController,
                    decoration: const InputDecoration(labelText: 'Father Name'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Father name is required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Admission number cannot be edited here.',
                    style: TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      final updated = MassStudent(
        id: student.id,
        name: nameController.text.trim(),
        fatherName: fatherController.text.trim(),
        rollNumber: student.rollNumber,
        className: student.className,
        section: student.section,
        studentId: student.studentId,
        initials: nameController.text
            .trim()
            .split(' ')
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join(),
      );

      context.read<StudentProvider>().updateStudent(updated);
      _message('Student information updated.');
    }

    nameController.dispose();
    fatherController.dispose();
  }

  Future<void> _changeStatus(MassStudent student, bool active) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(active ? 'Activate Student?' : 'Deactivate Student?'),
        content: Text(
          'Are you sure you want to ${active ? 'activate' : 'deactivate'} ${student.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<StudentProvider>().setStudentStatus(student.id, active);

      _message(active ? 'Student activated.' : 'Student deactivated.');
    }
  }

  Future<void> _assignClass({required List<String> studentIds}) async {
    final provider = context.read<StudentProvider>();

    if (provider.classes.isEmpty) {
      _message('No classes available.', error: true);
      return;
    }

    String? selectedClass;
    String selectedSection = 'General';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final sections = provider.classes
                .where((c) => c.name == selectedClass)
                .map((c) => c.section)
                .toSet()
                .toList();

            if (sections.isNotEmpty && !sections.contains(selectedSection)) {
              selectedSection = sections.first;
            }

            return AlertDialog(
              title: const Text('Class Assignment'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${studentIds.length} student(s) selected'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedClass,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'New Class'),
                    items: provider.classes
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.name,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedClass = value;
                        selectedSection = 'General';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedSection,
                    decoration: const InputDecoration(labelText: 'Section'),
                    items: (sections.isEmpty ? ['General'] : sections)
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedSection = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Current enrollment will be preserved in the provider history for this session.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedClass == null
                      ? null
                      : () => Navigator.pop(dialogContext, true),
                  child: const Text('Confirm Assignment'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && selectedClass != null && mounted) {
      provider.assignMultipleStudents(
        studentIds: studentIds,
        className: selectedClass!,
        section: selectedSection,
      );

      setState(() => _selectedStudents.clear());

      _message('Class assignment completed.');
    }
  }

  Future<void> _bulkStatus(bool active) async {
    if (_selectedStudents.isEmpty) return;

    final ids = _selectedStudents.toList();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(active ? 'Activate Selected?' : 'Deactivate Selected?'),
        content: Text(
          '${ids.length} students will be ${active ? 'activated' : 'deactivated'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<StudentProvider>().setMultipleStudentStatuses(ids, active);

      setState(() => _selectedStudents.clear());
      _message('Bulk status update completed.');
    }
  }

  Future<void> _exportStudents(List<MassStudent> students) async {
    final rows = <String>[
      'Name,Father Name,Student ID,Roll Number,Class,Section,Status',
      ...students.map((s) {
        final status = context.read<StudentProvider>().isStudentActive(s.id)
            ? 'Active'
            : 'Inactive';

        String escape(String value) => '"${value.replaceAll('"', '""')}"';

        return [
          escape(s.name),
          escape(s.fatherName),
          escape(s.studentId),
          escape(s.rollNumber),
          escape(s.className),
          escape(s.section),
          escape(status),
        ].join(',');
      }),
    ];

    await Clipboard.setData(ClipboardData(text: rows.join('\n')));

    if (mounted) {
      _message('CSV data copied. Paste it into Excel or a spreadsheet.');
    }
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7EAF0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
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
                    color: darkBlue,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(StudentProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width > 850 ? 4 : 2;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: width > 850 ? 2.1 : 1.8,
          children: [
            _statCard(
              'Total Students',
              '${provider.totalStudents}',
              Icons.groups,
              navy,
            ),
            _statCard(
              'Active Students',
              '${provider.activeStudents}',
              Icons.check_circle_outline,
              Colors.green,
            ),
            _statCard(
              'Inactive Students',
              '${provider.inactiveStudents}',
              Icons.person_off_outlined,
              Colors.orange,
            ),
            _statCard(
              'Classes',
              '${provider.totalClasses}',
              Icons.school_outlined,
              Colors.purple,
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilters(StudentProvider provider) {
    final classNames = provider.classes.map((c) => c.name).toSet().toList();

    final sections = provider.classes.map((c) => c.section).toSet().toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() => _page = 0),
            decoration: InputDecoration(
              hintText: 'Search name, father name, ID or roll number',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _page = 0);
                },
                icon: const Icon(Icons.close),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 650 ? 3 : 2;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 3.1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 8,
                children: [
                  _filterDropdown(
                    label: 'Class',
                    value: _classFilter,
                    items: ['All', ...classNames],
                    onChanged: (value) {
                      setState(() {
                        _classFilter = value ?? 'All';
                        _page = 0;
                      });
                    },
                  ),
                  _filterDropdown(
                    label: 'Section',
                    value: _sectionFilter,
                    items: ['All', ...sections],
                    onChanged: (value) {
                      setState(() {
                        _sectionFilter = value ?? 'All';
                        _page = 0;
                      });
                    },
                  ),
                  _filterDropdown(
                    label: 'Status',
                    value: _statusFilter,
                    items: const ['All', 'Active', 'Inactive'],
                    onChanged: (value) {
                      setState(() {
                        _statusFilter = value ?? 'All';
                        _page = 0;
                      });
                    },
                  ),
                  _filterDropdown(
                    label: 'Sort',
                    value: _sortBy,
                    items: const [
                      'Name A-Z',
                      'Name Z-A',
                      'Admission Number',
                      'Roll Number',
                    ],
                    onChanged: (value) {
                      setState(() => _sortBy = value ?? 'Name A-Z');
                    },
                  ),
                  _filterDropdown(
                    label: 'Gender',
                    value: _genderFilter,
                    items: const ['All', 'Male', 'Female'],
                    onChanged: (value) {
                      setState(() => _genderFilter = value ?? 'All');
                    },
                  ),
                  OutlinedButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.filter_alt_off),
                    label: const Text('Clear Filters'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
    );
  }

  Widget _buildStudentList(
    StudentProvider provider,
    List<MassStudent> students,
  ) {
    if (students.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(35),
        alignment: Alignment.center,
        child: const Column(
          children: [
            Icon(Icons.person_search_outlined, size: 55, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No students found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Try changing your search or filters.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final start = _page * _pageSize;
    final end = (start + _pageSize).clamp(0, students.length);
    final pageStudents = students.sublist(start, end);

    return Column(
      children: [
        if (_selectedStudents.isNotEmpty) _buildBulkActions(pageStudents),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 700) {
              return Column(
                children: pageStudents.map((student) {
                  return _studentCard(provider, student);
                }).toList(),
              );
            }

            return _desktopTable(provider, pageStudents);
          },
        ),
        const SizedBox(height: 14),
        _buildPagination(students.length),
      ],
    );
  }

  Widget _studentCard(StudentProvider provider, MassStudent student) {
    final active = provider.isStudentActive(student.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7EAF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Checkbox(
                  value: _selectedStudents.contains(student.id),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedStudents.add(student.id);
                      } else {
                        _selectedStudents.remove(student.id);
                      }
                    });
                  },
                ),
                CircleAvatar(
                  backgroundColor: navy.withOpacity(0.1),
                  child: Text(
                    student.initials,
                    style: const TextStyle(
                      color: navy,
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
                        student.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        student.studentId,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(active),
                PopupMenuButton<String>(
                  onSelected: (value) =>
                      _handleStudentAction(value, student, provider),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Text('View Profile'),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Student'),
                    ),
                    PopupMenuItem(
                      value: active ? 'deactivate' : 'activate',
                      child: Text(active ? 'Deactivate' : 'Activate'),
                    ),
                    const PopupMenuItem(
                      value: 'assign',
                      child: Text('Change Class'),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 22),
            _detailLine('Father', student.fatherName),
            _detailLine('Class', '${student.className} - ${student.section}'),
            _detailLine('Roll Number', student.rollNumber),
          ],
        ),
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desktopTable(StudentProvider provider, List<MassStudent> students) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(
              label: Checkbox(
                value:
                    students.isNotEmpty &&
                    students.every((s) => _selectedStudents.contains(s.id)),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedStudents.addAll(students.map((s) => s.id));
                    } else {
                      for (final student in students) {
                        _selectedStudents.remove(student.id);
                      }
                    }
                  });
                },
              ),
            ),
            const DataColumn(label: Text('Student')),
            const DataColumn(label: Text('Admission No.')),
            const DataColumn(label: Text('Father Name')),
            const DataColumn(label: Text('Class')),
            const DataColumn(label: Text('Section')),
            const DataColumn(label: Text('Status')),
            const DataColumn(label: Text('Actions')),
          ],
          rows: students.map((student) {
            final active = provider.isStudentActive(student.id);

            return DataRow(
              cells: [
                DataCell(
                  Checkbox(
                    value: _selectedStudents.contains(student.id),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedStudents.add(student.id);
                        } else {
                          _selectedStudents.remove(student.id);
                        }
                      });
                    },
                  ),
                ),
                DataCell(
                  InkWell(
                    onTap: () => _viewStudent(student),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          child: Text(
                            student.initials,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(student.name),
                      ],
                    ),
                  ),
                ),
                DataCell(Text(student.studentId)),
                DataCell(Text(student.fatherName)),
                DataCell(Text(student.className)),
                DataCell(Text(student.section)),
                DataCell(_statusBadge(active)),
                DataCell(
                  PopupMenuButton<String>(
                    onSelected: (value) =>
                        _handleStudentAction(value, student, provider),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'view', child: Text('View')),
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: active ? 'deactivate' : 'activate',
                        child: Text(active ? 'Deactivate' : 'Activate'),
                      ),
                      const PopupMenuItem(
                        value: 'assign',
                        child: Text('Change Class'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _statusBadge(bool active) {
    final color = active ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _handleStudentAction(
    String action,
    MassStudent student,
    StudentProvider provider,
  ) {
    switch (action) {
      case 'view':
        _viewStudent(student);
        break;
      case 'edit':
        _editStudent(student);
        break;
      case 'activate':
        _changeStatus(student, true);
        break;
      case 'deactivate':
        _changeStatus(student, false);
        break;
      case 'assign':
        _assignClass(studentIds: [student.id]);
        break;
    }
  }

  Widget _buildBulkActions(List<MassStudent> students) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: navy.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${_selectedStudents.length} selected',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          OutlinedButton.icon(
            onPressed: () =>
                _assignClass(studentIds: _selectedStudents.toList()),
            icon: const Icon(Icons.school_outlined),
            label: const Text('Assign Class'),
          ),
          OutlinedButton.icon(
            onPressed: () => _bulkStatus(true),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Activate'),
          ),
          OutlinedButton.icon(
            onPressed: () => _bulkStatus(false),
            icon: const Icon(Icons.block_outlined),
            label: const Text('Deactivate'),
          ),
          TextButton(
            onPressed: () => setState(() => _selectedStudents.clear()),
            child: const Text('Clear Selection'),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int total) {
    final totalPages = (total / _pageSize).ceil().clamp(1, 9999);

    if (_page >= totalPages) {
      _page = totalPages - 1;
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        Text(
          '$total records • Page ${_page + 1} of $totalPages',
          style: const TextStyle(color: Colors.blueGrey),
        ),
        DropdownButton<int>(
          value: _pageSize,
          items: const [10, 25, 50]
              .map(
                (size) =>
                    DropdownMenuItem(value: size, child: Text('$size / page')),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _pageSize = value;
                _page = 0;
              });
            }
          },
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: _page > 0 ? () => setState(() => _page--) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: _page + 1 < totalPages
                  ? () => setState(() => _page++)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStudentsTab(StudentProvider provider) {
    final students = _filteredStudents(provider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverview(provider),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Student Records',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: () => provider.refresh(),
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Export CSV',
                onPressed: () => _exportStudents(students),
                icon: const Icon(Icons.download_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFilters(provider),
          const SizedBox(height: 16),
          Text(
            'Showing ${students.length} student(s)',
            style: const TextStyle(
              color: Colors.blueGrey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _buildStudentList(provider, students),
        ],
      ),
    );
  }

  Widget _buildClassAssignmentTab(StudentProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Class Assignment',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Select a student and assign a new class or section.',
            style: TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Student',
                      border: OutlineInputBorder(),
                    ),
                    items: provider.students
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              '${s.name} • ${s.studentId}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (studentId) {
                      if (studentId != null) {
                        _assignClass(studentIds: [studentId]);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Choose a student above to open the assignment confirmation.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Current Class Distribution',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...provider.classes.map((schoolClass) {
            final count = provider.students
                .where((s) => s.className == schoolClass.name)
                .length;

            return Card(
              elevation: 0,
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.school_outlined)),
                title: Text(schoolClass.name),
                subtitle: Text('Section: ${schoolClass.section}'),
                trailing: Text(
                  '$count students',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          const Text(
            'Assignment History',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...provider.students.map((student) {
            final history = provider.getEnrollmentHistory(student.id);

            return Card(
              elevation: 0,
              child: ExpansionTile(
                title: Text(student.name),
                subtitle: Text(student.studentId),
                children: [
                  if (history.isEmpty)
                    const ListTile(title: Text('No history available'))
                  else
                    ...history.map(
                      (entry) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.history, color: navy),
                        title: Text(entry),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAddTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE9EFFA),
                child: Icon(Icons.person_add_alt_1, size: 42, color: navy),
              ),
              const SizedBox(height: 18),
              const Text(
                'Add New Student',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Open the existing admission form to register a new student.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _openAddStudent,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Open Admission Form'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: navy,
            foregroundColor: Colors.white,
            title: const Text(
              'Manage Students',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: provider.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: IndexedStack(
            index: _selectedTab,
            children: [
              _buildStudentsTab(provider),
              _buildAddTab(),
              _buildClassAssignmentTab(provider),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedTab,
            onTap: _changeTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: navy,
            unselectedItemColor: Colors.blueGrey,
            backgroundColor: Colors.white,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.groups_outlined),
                activeIcon: Icon(Icons.groups),
                label: 'Students',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_add_alt_1_outlined),
                activeIcon: Icon(Icons.person_add_alt_1),
                label: 'Add Student',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school_outlined),
                activeIcon: Icon(Icons.school),
                label: 'Class Assignment',
              ),
            ],
          ),
        );
      },
    );
  }
}
