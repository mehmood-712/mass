import 'package:flutter/material.dart';

import '../admin/add_student_screen.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  static const Color navyBlue = Color(0xFF002366);
  static const Color darkBlue = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF4F6FA);

  final TextEditingController _searchController = TextEditingController();

  String _selectedClass = 'All Classes';

  final List<Map<String, dynamic>> _students = [
    {
      'studentId': 'MASS-01-01-2025-001',
      'schoolCode': 'MASS-01',
      'admissionClass': '01',
      'enrollmentYear': '2025',
      'currentClass': '1',
      'sequenceNumber': '1',
      'name': 'Hamza Yousaf',
      'fatherName': 'Yousaf Ali',
      'dob': '11 February 2018',
      'gender': 'Male',
      'contact': '0300-555-0111',
      'address': 'House 18, Model Town, Lahore',
      'admissionDate': '7 December 2026',
      'isActive': true,
      'rollNumber': '001',
    },
    {
      'studentId': 'MASS-01-01-2025-002',
      'schoolCode': 'MASS-01',
      'admissionClass': '01',
      'enrollmentYear': '2025',
      'currentClass': '1',
      'sequenceNumber': '2',
      'name': 'Aiman Siddiqui',
      'fatherName': 'Sajid Siddiqui',
      'dob': '6 May 2018',
      'gender': 'Female',
      'contact': '0300-555-0112',
      'address': 'House 7, Johar Town, Lahore',
      'admissionDate': '7 December 2026',
      'isActive': true,
      'rollNumber': '002',
    },
    {
      'studentId': 'MASS-01-01-2025-003',
      'schoolCode': 'MASS-01',
      'admissionClass': '01',
      'enrollmentYear': '2025',
      'currentClass': '1',
      'sequenceNumber': '3',
      'name': 'Abdullah Qureshi',
      'fatherName': 'Tariq Qureshi',
      'dob': '23 January 2018',
      'gender': 'Male',
      'contact': '0300-555-0113',
      'address': 'House 24, Faisal Town, Lahore',
      'admissionDate': '7 December 2026',
      'isActive': true,
      'rollNumber': '003',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredStudents {
    final query = _searchController.text.trim().toLowerCase();

    return _students.where((student) {
      final matchesSearch =
          student['name'].toString().toLowerCase().contains(query) ||
          student['studentId'].toString().toLowerCase().contains(query) ||
          student['rollNumber'].toString().toLowerCase().contains(query);

      final matchesClass =
          _selectedClass == 'All Classes' ||
          student['currentClass'].toString() == _selectedClass;

      return matchesSearch && matchesClass;
    }).toList();
  }

  int get _totalStudents => _students.length;

  int get _activeStudents =>
      _students.where((student) => student['isActive'] == true).length;

  int get _inactiveStudents => _totalStudents - _activeStudents;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Manage Students',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildClassFilter(),
                  const SizedBox(height: 22),
                  _buildStudentListHeader(),
                  const SizedBox(height: 12),

                  if (_filteredStudents.isEmpty)
                    _buildEmptyState()
                  else
                    ..._filteredStudents.map(
                      (student) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildStudentCard(student),
                      ),
                    ),

                  const SizedBox(height: 8),
                  _buildAddStudentButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navyBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Students',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            "Manage your school's student records",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total',
                  _totalStudents,
                  Icons.groups_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Active',
                  _activeStudents,
                  Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Inactive',
                  _inactiveStudents,
                  Icons.person_off_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(height: 7),
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search name, Student ID or Roll No.',
        hintStyle: const TextStyle(fontSize: 13),
        prefixIcon: const Icon(Icons.search, color: navyBlue),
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
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navyBlue),
        ),
      ),
    );
  }

  Widget _buildClassFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedClass,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: navyBlue),
          items: const [
            DropdownMenuItem(value: 'All Classes', child: Text('All Classes')),
            DropdownMenuItem(value: '1', child: Text('Class 1')),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedClass = value;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildStudentListHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Student List',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: navyBlue,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: navyBlue.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_filteredStudents.length} Students',
            style: const TextStyle(
              color: navyBlue,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final bool isActive = student['isActive'] == true;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: navyBlue.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  student['gender'] == 'Female'
                      ? Icons.person_outline
                      : Icons.person,
                  color: navyBlue,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student['name'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      student['studentId'],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(isActive),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _buildCardInfo(
                  'Class',
                  'Class ${student['currentClass']}',
                ),
              ),
              Expanded(
                child: _buildCardInfo('Roll No.', student['rollNumber']),
              ),
              Expanded(child: _buildCardInfo('Gender', student['gender'])),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showStudentDetails(student),
              style: TextButton.styleFrom(foregroundColor: navyBlue),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View Details',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(width: 5),
                  Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    final color = isActive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.person_search_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'No students found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Text(
            'Try another name, ID or class.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildAddStudentButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddStudentScreen()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(
          'Add New Student',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: navyBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _showStudentDetails(Map<String, dynamic> student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.80,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        _buildDetailsHeader(student),
                        const SizedBox(height: 20),

                        _buildDetailsSection(
                          'Personal Information',
                          Icons.person_outline,
                          [
                            _buildDetailsRow('Full Name', student['name']),
                            _buildDetailsRow(
                              'Father Name',
                              student['fatherName'],
                            ),
                            _buildDetailsRow('Date of Birth', student['dob']),
                            _buildDetailsRow('Gender', student['gender']),
                            _buildDetailsRow(
                              'Parent Contact',
                              student['contact'],
                            ),
                            _buildDetailsRow(
                              'Home Address',
                              student['address'],
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        _buildDetailsSection(
                          'Admission Information',
                          Icons.assignment_outlined,
                          [
                            _buildDetailsRow(
                              'Student ID',
                              student['studentId'],
                            ),
                            _buildDetailsRow(
                              'School Code',
                              student['schoolCode'],
                            ),
                            _buildDetailsRow(
                              'Admission Class',
                              'Class ${student['admissionClass']}',
                            ),
                            _buildDetailsRow(
                              'Enrollment Year',
                              student['enrollmentYear'],
                            ),
                            _buildDetailsRow(
                              'Admission Date',
                              student['admissionDate'],
                            ),
                            _buildDetailsRow(
                              'Sequence Number',
                              student['sequenceNumber'].toString().padLeft(
                                3,
                                '0',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        _buildDetailsSection(
                          'Academic Information',
                          Icons.school_outlined,
                          [
                            _buildDetailsRow(
                              'Current Class',
                              'Class ${student['currentClass']}',
                            ),
                            _buildDetailsRow(
                              'Roll Number',
                              student['rollNumber'],
                            ),
                            _buildDetailsRow(
                              'Status',
                              student['isActive'] == true
                                  ? 'Active'
                                  : 'Inactive',
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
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

  Widget _buildDetailsHeader(Map<String, dynamic> student) {
    return Column(
      children: [
        Container(
          width: 65,
          height: 65,
          decoration: BoxDecoration(
            color: navyBlue.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, color: navyBlue, size: 35),
        ),
        const SizedBox(height: 10),
        Text(
          student['name'],
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: navyBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          student['studentId'],
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 10),
        _buildStatusBadge(student['isActive'] == true),
      ],
    );
  }

  Widget _buildDetailsSection(String title, IconData icon, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: navyBlue, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: navyBlue,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildDetailsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
