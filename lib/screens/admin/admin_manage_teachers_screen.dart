import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'add_teacher_screen.dart';

class _DemoTeacher {
  final String id;
  String name;
  String email;
  String phone;
  String gender;
  String qualification;
  String specialization;
  DateTime dateOfBirth;
  DateTime joiningDate;
  String status;

  _DemoTeacher({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.qualification,
    required this.specialization,
    required this.dateOfBirth,
    required this.joiningDate,
    required this.status,
  });
}

class AdminManageTeachersScreen extends StatefulWidget {
  const AdminManageTeachersScreen({super.key});

  @override
  State<AdminManageTeachersScreen> createState() =>
      _AdminManageTeachersScreenState();
}

class _AdminManageTeachersScreenState extends State<AdminManageTeachersScreen> {
  int _selectedTab = 0;

  final TextEditingController _searchController = TextEditingController();

  String _statusFilter = 'All';
  String _subjectFilter = 'All';

  final List<String> _subjects = [
    'English',
    'Urdu',
    'Mathematics',
    'Science',
    'Islamiat',
    'Social Studies',
    'Computer Science',
  ];

  final List<String> _classes = [
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
  ];

  final List<_DemoTeacher> _teachers = [
    _DemoTeacher(
      id: 'TCH-001',
      name: 'Muhammad Hamza',
      email: 'hamza@mass.edu.pk',
      phone: '03001234567',
      gender: 'Male',
      qualification: 'M.A English',
      specialization: 'English',
      dateOfBirth: DateTime(1990, 4, 12),
      joiningDate: DateTime(2023, 1, 10),
      status: 'Active',
    ),
    _DemoTeacher(
      id: 'TCH-002',
      name: 'Ayesha Siddiqua',
      email: 'ayesha@mass.edu.pk',
      phone: '03011234567',
      gender: 'Female',
      qualification: 'M.A Urdu',
      specialization: 'Urdu',
      dateOfBirth: DateTime(1992, 6, 15),
      joiningDate: DateTime(2023, 2, 5),
      status: 'Active',
    ),
    _DemoTeacher(
      id: 'TCH-003',
      name: 'Usman Ghani',
      email: 'usman@mass.edu.pk',
      phone: '03021234567',
      gender: 'Male',
      qualification: 'M.Sc Mathematics',
      specialization: 'Mathematics',
      dateOfBirth: DateTime(1988, 8, 20),
      joiningDate: DateTime(2022, 8, 1),
      status: 'Active',
    ),
    _DemoTeacher(
      id: 'TCH-004',
      name: 'Fatima Zahra',
      email: 'fatima@mass.edu.pk',
      phone: '03031234567',
      gender: 'Female',
      qualification: 'M.Sc Science',
      specialization: 'Science',
      dateOfBirth: DateTime(1991, 3, 18),
      joiningDate: DateTime(2024, 1, 8),
      status: 'Active',
    ),
    _DemoTeacher(
      id: 'TCH-005',
      name: 'Bilal Ahmed',
      email: 'bilal@mass.edu.pk',
      phone: '03041234567',
      gender: 'Male',
      qualification: 'M.A Islamiat',
      specialization: 'Islamiat',
      dateOfBirth: DateTime(1989, 11, 7),
      joiningDate: DateTime(2023, 5, 12),
      status: 'Inactive',
    ),
    _DemoTeacher(
      id: 'TCH-006',
      name: 'Zainab Noor',
      email: 'zainab@mass.edu.pk',
      phone: '03051234567',
      gender: 'Female',
      qualification: 'M.A Social Studies',
      specialization: 'Social Studies',
      dateOfBirth: DateTime(1993, 2, 11),
      joiningDate: DateTime(2024, 3, 1),
      status: 'Active',
    ),
  ];

  // Local demo assignments. These are not saved in Supabase.
  final Map<String, Set<String>> _teacherSubjects = {
    'TCH-001': {'English'},
    'TCH-002': {'Urdu'},
    'TCH-003': {'Mathematics'},
    'TCH-004': {'Science'},
    'TCH-005': {'Islamiat'},
    'TCH-006': {'Social Studies'},
  };

  final Map<String, Set<String>> _teacherClasses = {
    'TCH-001': {'Class 1', 'Class 2'},
    'TCH-002': {'Class 3', 'Class 4'},
    'TCH-003': {'Class 5', 'Class 6'},
    'TCH-004': {'Class 7'},
    'TCH-005': {'Class 8'},
    'TCH-006': {'Class 1', 'Class 5'},
  };

  List<_DemoTeacher> get _filteredTeachers {
    final query = _searchController.text.trim().toLowerCase();

    return _teachers.where((teacher) {
      final matchesSearch =
          teacher.name.toLowerCase().contains(query) ||
          teacher.email.toLowerCase().contains(query) ||
          teacher.id.toLowerCase().contains(query) ||
          teacher.phone.contains(query);

      final matchesStatus =
          _statusFilter == 'All' || teacher.status == _statusFilter;

      final matchesSubject =
          _subjectFilter == 'All' ||
          (_teacherSubjects[teacher.id]?.contains(_subjectFilter) ?? false) ||
          teacher.specialization == _subjectFilter;

      return matchesSearch && matchesStatus && matchesSubject;
    }).toList();
  }

  int get _activeCount =>
      _teachers.where((teacher) => teacher.status == 'Active').length;

  int get _inactiveCount =>
      _teachers.where((teacher) => teacher.status == 'Inactive').length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _generateTeacherId() {
    int number = _teachers.length + 1;
    String id = 'TCH-${number.toString().padLeft(3, '0')}';

    while (_teachers.any((teacher) => teacher.id == id)) {
      number++;
      id = 'TCH-${number.toString().padLeft(3, '0')}';
    }

    return id;
  }

  Future<void> _openAddTeacher() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddTeacherScreen()),
    );

    if (!mounted || result == null) return;

    final email = (result['email'] ?? '').toString().toLowerCase();

    final duplicateEmail = _teachers.any(
      (teacher) => teacher.email.toLowerCase() == email,
    );

    if (duplicateEmail) {
      _showMessage('This email already exists in demo records.');
      return;
    }

    final specialization = (result['specialization'] ?? '').toString().trim();

    setState(() {
      final teacher = _DemoTeacher(
        id: _generateTeacherId(),
        name: (result['full_name'] ?? '').toString(),
        email: email,
        phone: (result['phone'] ?? '').toString(),
        gender: (result['gender'] ?? '').toString(),
        qualification: (result['qualification'] ?? '').toString(),
        specialization: specialization.isEmpty
            ? 'Not assigned'
            : specialization,
        dateOfBirth:
            DateTime.tryParse((result['date_of_birth'] ?? '').toString()) ??
            DateTime(1995),
        joiningDate:
            DateTime.tryParse((result['joining_date'] ?? '').toString()) ??
            DateTime.now(),
        status: (result['employment_status'] ?? 'Active').toString(),
      );

      _teachers.add(teacher);
      _teacherSubjects[teacher.id] = specialization.isEmpty
          ? <String>{}
          : <String>{specialization};
      _teacherClasses[teacher.id] = <String>{};
      _selectedTab = 0;
    });

    _showMessage('Teacher added to local demo records.');
  }

  void _toggleStatus(_DemoTeacher teacher) {
    setState(() {
      teacher.status = teacher.status == 'Active' ? 'Inactive' : 'Active';
    });

    _showMessage('${teacher.name} is now ${teacher.status}.');
  }

  Future<void> _deleteTeacher(_DemoTeacher teacher) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Teacher'),
        content: Text(
          'Are you sure you want to delete ${teacher.name} from demo records?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _teachers.removeWhere((item) => item.id == teacher.id);
      _teacherSubjects.remove(teacher.id);
      _teacherClasses.remove(teacher.id);
    });

    _showMessage('Teacher deleted from local demo records.');
  }

  Future<void> _editTeacher(_DemoTeacher teacher) async {
    final nameController = TextEditingController(text: teacher.name);
    final emailController = TextEditingController(text: teacher.email);
    final phoneController = TextEditingController(text: teacher.phone);
    final qualificationController = TextEditingController(
      text: teacher.qualification,
    );
    final specializationController = TextEditingController(
      text: teacher.specialization,
    );

    String gender = teacher.gender;
    String status = teacher.status;

    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Teacher'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _dialogField(nameController, 'Full Name'),
                        _dialogField(
                          emailController,
                          'Email Address',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        _dialogField(phoneController, 'Phone Number'),
                        _dialogField(qualificationController, 'Qualification'),
                        _dialogField(
                          specializationController,
                          'Specialization',
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: gender,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Male', 'Female', 'Other']
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => gender = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: status,
                          decoration: const InputDecoration(
                            labelText: 'Employment Status',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Active', 'Inactive']
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => status = value);
                            }
                          },
                        ),
                      ],
                    ),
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
      },
    );

    if (saved == true && mounted) {
      final newEmail = emailController.text.trim().toLowerCase();

      final duplicate = _teachers.any(
        (item) => item.id != teacher.id && item.email.toLowerCase() == newEmail,
      );

      if (duplicate) {
        _showMessage('Another teacher already uses this email.');
      } else {
        setState(() {
          teacher.name = nameController.text.trim();
          teacher.email = newEmail;
          teacher.phone = phoneController.text.trim();
          teacher.qualification = qualificationController.text.trim();
          teacher.specialization = specializationController.text.trim();
          teacher.gender = gender;
          teacher.status = status;
        });

        _showMessage('Teacher information updated.');
      }
    }

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    qualificationController.dispose();
    specializationController.dispose();
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }

          if (label == 'Email Address' &&
              !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
            return 'Enter a valid email';
          }

          return null;
        },
      ),
    );
  }

  void _showTeacherDetails(_DemoTeacher teacher) {
    final subjects = _teacherSubjects[teacher.id] ?? {};
    final classes = _teacherClasses[teacher.id] ?? {};

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Teacher Profile'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      teacher.name.isEmpty
                          ? '?'
                          : teacher.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    teacher.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    teacher.id,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Divider(height: 28),
                _detailRow('Email', teacher.email),
                _detailRow('Phone', teacher.phone),
                _detailRow('Gender', teacher.gender),
                _detailRow('Date of Birth', _formatDate(teacher.dateOfBirth)),
                _detailRow('Qualification', teacher.qualification),
                _detailRow('Specialization', teacher.specialization),
                _detailRow('Joining Date', _formatDate(teacher.joiningDate)),
                _detailRow('Employment Status', teacher.status),
                _detailRow(
                  'Assigned Subjects',
                  subjects.isEmpty ? 'Not assigned' : subjects.join(', '),
                ),
                _detailRow(
                  'Assigned Classes',
                  classes.isEmpty ? 'Not assigned' : classes.join(', '),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _editTeacher(teacher);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAssignmentDialog() async {
    if (_teachers.isEmpty) {
      _showMessage('Add a teacher before creating assignments.');
      return;
    }

    String selectedTeacherId = _teachers.first.id;
    String assignmentType = 'Subject';
    String selectedItem = _subjects.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final items = assignmentType == 'Subject' ? _subjects : _classes;

            if (!items.contains(selectedItem)) {
              selectedItem = items.first;
            }

            return AlertDialog(
              title: const Text('Create Assignment'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedTeacherId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Teacher',
                        border: OutlineInputBorder(),
                      ),
                      items: _teachers.map((teacher) {
                        return DropdownMenuItem(
                          value: teacher.id,
                          child: Text(teacher.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedTeacherId = value);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: assignmentType,
                      decoration: const InputDecoration(
                        labelText: 'Assignment Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Subject',
                          child: Text('Teacher - Subject'),
                        ),
                        DropdownMenuItem(
                          value: 'Class',
                          child: Text('Teacher - Class'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            assignmentType = value;
                            selectedItem = value == 'Subject'
                                ? _subjects.first
                                : _classes.first;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedItem,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: assignmentType == 'Subject'
                            ? 'Select Subject'
                            : 'Select Class',
                        border: const OutlineInputBorder(),
                      ),
                      items: items.map((item) {
                        return DropdownMenuItem(value: item, child: Text(item));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedItem = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Assign'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true || !mounted) return;

    setState(() {
      if (assignmentType == 'Subject') {
        _teacherSubjects
            .putIfAbsent(selectedTeacherId, () => <String>{})
            .add(selectedItem);
      } else {
        _teacherClasses
            .putIfAbsent(selectedTeacherId, () => <String>{})
            .add(selectedItem);
      }
    });

    _showMessage('$assignmentType assignment added.');
  }

  void _removeAssignment(String teacherId, String item, bool isSubject) {
    setState(() {
      if (isSubject) {
        _teacherSubjects[teacherId]?.remove(item);
      } else {
        _teacherClasses[teacherId]?.remove(item);
      }
    });

    _showMessage('Assignment removed.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Manage Teachers'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildTeachersTab(),
          _buildAddTab(),
          _buildAssignmentsTab(),
          _buildOverviewTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            _openAddTeacher();
          } else {
            setState(() => _selectedTab = index);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            activeIcon: Icon(Icons.people_alt),
            label: 'Teachers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_add_alt_1),
            label: 'Add Teacher',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Assignments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Overview',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // TAB 1: TEACHERS
  // ---------------------------------------------------------

  Widget _buildTeachersTab() {
    final teachers = _filteredTeachers;

    return Column(
      children: [
        _buildStatistics(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by name, ID, email or phone...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                  items: ['All', 'Active', 'Inactive']
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _statusFilter = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _subjectFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                  items: ['All', ..._subjects]
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _subjectFilter = value);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Text(
                '${teachers.length} teachers found',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _statusFilter = 'All';
                    _subjectFilter = 'All';
                    _searchController.clear();
                  });
                },
                icon: const Icon(Icons.filter_alt_off, size: 18),
                label: const Text('Clear filters'),
              ),
            ],
          ),
        ),
        Expanded(
          child: teachers.isEmpty
              ? _buildEmptyState(
                  'No teachers found',
                  'Try changing your search or filters.',
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 850) {
                      return _buildTeacherTable(teachers);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: teachers.length,
                      itemBuilder: (context, index) {
                        return _buildTeacherCard(teachers[index]);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              'Total',
              _teachers.length.toString(),
              Icons.people_alt_outlined,
              AppTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              'Active',
              _activeCount.toString(),
              Icons.check_circle_outline,
              Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              'Inactive',
              _inactiveCount.toString(),
              Icons.pause_circle_outline,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTeacherCard(_DemoTeacher teacher) {
    final subjects = _teacherSubjects[teacher.id] ?? {};
    final classes = _teacherClasses[teacher.id] ?? {};

    final isActive = teacher.status == 'Active';

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                  child: Text(
                    teacher.name.isEmpty ? '?' : teacher.name[0].toUpperCase(),
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        teacher.id,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(teacher.status),
              ],
            ),
            const Divider(height: 24),
            _smallInfo(Icons.email_outlined, teacher.email),
            const SizedBox(height: 7),
            _smallInfo(Icons.phone_outlined, teacher.phone),
            const SizedBox(height: 7),
            _smallInfo(
              Icons.menu_book_outlined,
              subjects.isEmpty ? teacher.specialization : subjects.join(', '),
            ),
            const SizedBox(height: 7),
            _smallInfo(
              Icons.class_outlined,
              classes.isEmpty ? 'No class assigned' : classes.join(', '),
            ),
            const Divider(height: 22),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 4,
              runSpacing: 4,
              children: [
                _actionButton(
                  Icons.visibility_outlined,
                  'View',
                  () => _showTeacherDetails(teacher),
                ),
                _actionButton(
                  Icons.edit_outlined,
                  'Edit',
                  () => _editTeacher(teacher),
                ),
                _actionButton(
                  isActive ? Icons.pause_circle_outline : Icons.play_circle,
                  isActive ? 'Disable' : 'Activate',
                  () => _toggleStatus(teacher),
                ),
                _actionButton(
                  Icons.delete_outline,
                  'Delete',
                  () => _deleteTeacher(teacher),
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 17, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    final active = status == 'Active';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? Colors.green.withOpacity(0.1)
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: active ? Colors.green : Colors.orange,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _actionButton(
    IconData icon,
    String label,
    VoidCallback onPressed, {
    Color? color,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16, color: color ?? AppTheme.primary),
      label: Text(
        label,
        style: TextStyle(fontSize: 12, color: color ?? AppTheme.primary),
      ),
    );
  }

  Widget _buildTeacherTable(List<_DemoTeacher> teachers) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          AppTheme.primary.withOpacity(0.08),
        ),
        columns: const [
          DataColumn(label: Text('Teacher')),
          DataColumn(label: Text('Teacher ID')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Subject')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Actions')),
        ],
        rows: teachers.map((teacher) {
          return DataRow(
            cells: [
              DataCell(Text(teacher.name)),
              DataCell(Text(teacher.id)),
              DataCell(Text(teacher.email)),
              DataCell(
                Text(
                  (_teacherSubjects[teacher.id] ?? {}).join(', ').isEmpty
                      ? teacher.specialization
                      : (_teacherSubjects[teacher.id] ?? {}).join(', '),
                ),
              ),
              DataCell(_statusBadge(teacher.status)),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      tooltip: 'View',
                      onPressed: () => _showTeacherDetails(teacher),
                      icon: const Icon(Icons.visibility_outlined),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => _editTeacher(teacher),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Activate / Deactivate',
                      onPressed: () => _toggleStatus(teacher),
                      icon: const Icon(Icons.toggle_on_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      onPressed: () => _deleteTeacher(teacher),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------
  // TAB 2: ADD TEACHER
  // ---------------------------------------------------------

  Widget _buildAddTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_add_alt_1, size: 65, color: AppTheme.primary),
            const SizedBox(height: 18),
            const Text(
              'Add New Teacher',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Open the existing teacher registration form to add a new teacher to local demo records.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _openAddTeacher,
              icon: const Icon(Icons.person_add),
              label: const Text('Open Add Teacher Form'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'New teacher records are temporary demo data.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // TAB 3: ASSIGNMENTS
  // ---------------------------------------------------------

  Widget _buildAssignmentsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Teacher Assignments',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _openAssignmentDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Assign'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _teachers.isEmpty
              ? _buildEmptyState(
                  'No teachers available',
                  'Add a teacher before creating assignments.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: _teachers.length,
                  itemBuilder: (context, index) {
                    final teacher = _teachers[index];
                    final subjects = _teacherSubjects[teacher.id] ?? {};
                    final classes = _teacherClasses[teacher.id] ?? {};

                    return Card(
                      color: AppTheme.surface,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppTheme.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppTheme.primary.withOpacity(
                                    0.1,
                                  ),
                                  child: Text(
                                    teacher.name[0].toUpperCase(),
                                    style: TextStyle(color: AppTheme.primary),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        teacher.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        teacher.id,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _statusBadge(teacher.status),
                              ],
                            ),
                            const Divider(height: 24),
                            const Text(
                              'Subjects',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 7),
                            if (subjects.isEmpty)
                              const Text(
                                'No subject assigned',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: subjects.map((subject) {
                                  return Chip(
                                    label: Text(subject),
                                    onDeleted: () => _removeAssignment(
                                      teacher.id,
                                      subject,
                                      true,
                                    ),
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 12),
                            const Text(
                              'Classes',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 7),
                            if (classes.isEmpty)
                              const Text(
                                'No class assigned',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: classes.map((schoolClass) {
                                  return Chip(
                                    label: Text(schoolClass),
                                    onDeleted: () => _removeAssignment(
                                      teacher.id,
                                      schoolClass,
                                      false,
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // TAB 4: OVERVIEW
  // ---------------------------------------------------------

  Widget _buildOverviewTab() {
    final Map<String, int> subjectCounts = {};

    for (final teacher in _teachers) {
      final subjects = _teacherSubjects[teacher.id] ?? {};

      for (final subject in subjects) {
        subjectCounts[subject] = (subjectCounts[subject] ?? 0) + 1;
      }
    }

    final totalSubjectAssignments = _teacherSubjects.values.fold<int>(
      0,
      (total, subjects) => total + subjects.length,
    );

    final totalClassAssignments = _teacherClasses.values.fold<int>(
      0,
      (total, classes) => total + classes.length,
    );

    final recentTeachers = _teachers.reversed.take(5).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Teachers Overview',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width >= 700 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            _overviewCard(
              'Total Teachers',
              _teachers.length.toString(),
              Icons.people,
              AppTheme.primary,
            ),
            _overviewCard(
              'Active Teachers',
              _activeCount.toString(),
              Icons.check_circle,
              Colors.green,
            ),
            _overviewCard(
              'Inactive Teachers',
              _inactiveCount.toString(),
              Icons.pause_circle,
              Colors.orange,
            ),
            _overviewCard(
              'Subjects Assigned',
              totalSubjectAssignments.toString(),
              Icons.menu_book,
              Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 22),
        _overviewSectionTitle('Subject Distribution'),
        const SizedBox(height: 10),
        if (subjectCounts.isEmpty)
          const Text('No subject assignments available.')
        else
          ...subjectCounts.entries.map((entry) {
            final percentage = _teachers.isEmpty
                ? 0.0
                : entry.value / _teachers.length;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(entry.key)),
                      Text(
                        '${entry.value} teacher(s)',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percentage.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppTheme.border,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 12),
        _overviewSectionTitle('Assignment Summary'),
        const SizedBox(height: 10),
        _summaryRow(
          'Teacher - Subject Assignments',
          totalSubjectAssignments.toString(),
          Icons.menu_book_outlined,
        ),
        _summaryRow(
          'Teacher - Class Assignments',
          totalClassAssignments.toString(),
          Icons.class_outlined,
        ),
        const SizedBox(height: 20),
        _overviewSectionTitle('Recent Teachers'),
        const SizedBox(height: 10),
        if (recentTeachers.isEmpty)
          const Text('No teachers available.')
        else
          ...recentTeachers.map((teacher) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppTheme.primary.withOpacity(0.1),
                child: Text(
                  teacher.name[0].toUpperCase(),
                  style: TextStyle(color: AppTheme.primary),
                ),
              ),
              title: Text(teacher.name),
              subtitle: Text('${teacher.id} • ${teacher.specialization}'),
              trailing: _statusBadge(teacher.status),
              onTap: () => _showTeacherDetails(teacher),
            );
          }),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Demo mode: These statistics are calculated from local sample records. They are not official school reports.',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _overviewCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 21,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _overviewSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _summaryRow(String title, String value, IconData icon) {
    return Card(
      color: AppTheme.surface,
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String description) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
