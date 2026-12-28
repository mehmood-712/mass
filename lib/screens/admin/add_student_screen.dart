import 'package:flutter/material.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _parentContactController = TextEditingController();
  final _addressController = TextEditingController();

  DateTime? _dateOfBirth;
  DateTime? _admissionDate;

  String? _gender;
  String? _admissionClass;
  String? _enrollmentYear;

  final Color navyBlue = const Color(0xFF002366);
  final Color darkBlue = const Color(0xFF0A1D56);

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _parentContactController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool isBirthDate}) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isBirthDate ? DateTime(2018, 1, 1) : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selectedDate == null) return;

    setState(() {
      if (isBirthDate) {
        _dateOfBirth = selectedDate;
      } else {
        _admissionDate = selectedDate;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'This field is required';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDCE1EA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: navyBlue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: const Icon(Icons.calendar_month_outlined),
            ),
            child: Text(
              date == null
                  ? 'MM/DD/YYYY' // Placeholder jab date null ho
                  : _formatDate(date), // Formatted date jab date null na ho
              style: TextStyle(
                color: date == null ? Colors.grey : Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null) return 'Please select an option';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: darkBlue,
        ),
      ),
    );
  }

  void _saveStudent() {
    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null || _admissionDate == null || _gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
      return;
    }

    final studentData = {
      'full_name': _nameController.text.trim(),
      'father_name': _fatherNameController.text.trim(),
      'date_of_birth': _dateOfBirth,
      'gender': _gender,
      'parent_contact_number': _parentContactController.text.trim(),
      'home_address': _addressController.text.trim(),
      'admission_date': _admissionDate,
      'initial_admission_class': _admissionClass,
      'initial_enrollment_year': int.parse(_enrollmentYear!),
    };

    // Add this line here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Student saved successfully!')),
    );

    Navigator.pop(context, studentData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'Add New Student',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Personal Information'),

                _buildTextField(
                  label: 'Student Full Name *',
                  hint: 'Enter full name',
                  controller: _nameController,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  label: "Father's Name *",
                  hint: "Enter father's name",
                  controller: _fatherNameController,
                ),
                const SizedBox(height: 16),

                _buildDateField(
                  label: 'Date of Birth *',
                  date: _dateOfBirth,
                  onTap: () => _selectDate(isBirthDate: true),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Gender *',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: InputDecoration(
                    hintText: 'Select gender',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                  ],
                  onChanged: (value) {
                    setState(() => _gender = value);
                  },
                  validator: (value) =>
                      value == null ? 'Please select gender' : null,
                ),

                const SizedBox(height: 24),
                _buildSectionTitle('Contact Information'),

                _buildTextField(
                  label: 'Parent Contact Number *',
                  hint: '03XX-XXXXXXX',
                  controller: _parentContactController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  label: 'Home Address *',
                  hint: 'Enter complete home address',
                  controller: _addressController,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),
                _buildSectionTitle('Admission Information'),

                _buildDateField(
                  label: 'Admission Date *',
                  date: _admissionDate,
                  onTap: () => _selectDate(isBirthDate: false),
                ),
                const SizedBox(height: 16),

                _buildDropdown(
                  label: 'Admission Class *',
                  value: _admissionClass,
                  items: List.generate(
                    10,
                    (index) => (index + 1).toString().padLeft(2, '0'),
                  ),
                  hint: 'Select class',
                  onChanged: (value) {
                    setState(() => _admissionClass = value);
                  },
                ),
                const SizedBox(height: 16),

                _buildDropdown(
                  label: 'Enrollment Year *',
                  value: _enrollmentYear,
                  items: List.generate(
                    10,
                    (index) => (2026 - index).toString(),
                  ),
                  hint: 'Select year',
                  onChanged: (value) {
                    setState(() => _enrollmentYear = value);
                  },
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saveStudent,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text(
                      'Save Student',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
