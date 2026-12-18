import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_attendance_data.dart';
import '../features/auth/auth_provider.dart';
import '../features/student/student_provider.dart';
import '../features/attendance/leave_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  final List<String> _leaveReasons = [
    'Illness',
    'Out of Station',
    'Emergency Leave',
  ];

  DateTime? _selectedDate;
  String? _selectedReason;

  List<MassLeaveRequest> _getStudentRequests(
    List<MassLeaveRequest> allRequests,
    MassStudent student,
  ) {
    return allRequests
        .where((request) => request.rollNumber == student.rollNumber)
        .toList()
      ..sort((a, b) => b.leaveDate.compareTo(a.leaveDate));
  }

  Future<void> _selectDate() async {
    final today = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 1),
      helpText: 'Select Leave Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme
                .copyWith(primary: AppTheme.imperialBlue),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _submitRequest(MassStudent student, List<MassLeaveRequest> allRequests) {
    if (_selectedDate == null || _selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select leave date and reason.')),
      );
      return;
    }

    final alreadyRequested = allRequests.any(
      (request) =>
          request.rollNumber == student.rollNumber &&
          request.leaveDate.year == _selectedDate!.year &&
          request.leaveDate.month == _selectedDate!.month &&
          request.leaveDate.day == _selectedDate!.day,
    );

    if (alreadyRequested) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A leave request already exists for this date.'),
        ),
      );
      return;
    }

    final leaveRequest = MassLeaveRequest(
      studentName: student.name,
      rollNumber: student.rollNumber,
      className: student.className,
      leaveDate: _selectedDate!,
      reason: _selectedReason!,
      status: 'Pending',
    );

    context.read<LeaveProvider>().addLeaveRequest(leaveRequest);

    setState(() {
      _selectedDate = null;
      _selectedReason = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leave request submitted successfully.'),
        backgroundColor: AppTheme.present,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final authProvider = context.watch<AuthProvider>();
    final leaveProvider = context.watch<LeaveProvider>();

    final students = studentProvider.students;

    if (students.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text(
            'Leave Request',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppTheme.imperialBlue,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('No student information available.')),
      );
    }

    final identity = authProvider.userId;

    final student = students.firstWhere(
      (item) => item.studentId == identity || item.rollNumber == identity,
      orElse: () => students.first,
    );

    final allRequests = leaveProvider.leaveRequests;
    final requests = _getStudentRequests(allRequests, student);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Leave Request',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.imperialBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionHeader(
              title: 'Apply for Leave',
              subtitle: 'Submit a leave request for your absence.',
            ),
            const SizedBox(height: 18),

            _buildStudentCard(student),
            const SizedBox(height: 24),

            _buildLeaveForm(student, allRequests),
            const SizedBox(height: 28),

            SectionHeader(
              title: 'My Leave Requests',
              subtitle: '${requests.length} request(s) submitted',
            ),
            const SizedBox(height: 14),

            if (requests.isEmpty)
              const EmptyState(
                title: 'No Leave Requests',
                message: 'Your submitted leave requests will appear here.',
              )
            else
              ...requests.map(_buildRequestCard),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(MassStudent student) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.10),
            child: Text(
              student.initials,
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${student.className} • Roll No. ${student.rollNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.school_outlined, color: AppTheme.primary),
        ],
      ),
    );
  }

  Widget _buildLeaveForm(
    MassStudent student,
    List<MassLeaveRequest> allRequests,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave Details',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Leave Date',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedDate == null
                          ? 'Select leave date'
                          : _formatDate(_selectedDate!),
                      style: TextStyle(
                        fontSize: 14,
                        color: _selectedDate == null
                            ? AppTheme.textSecondary
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Reason for Leave',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: _selectedReason,
            decoration: InputDecoration(
              hintText: 'Select leave reason',
              prefixIcon: const Icon(
                Icons.info_outline,
                color: AppTheme.primary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
            items: _leaveReasons.map((reason) {
              return DropdownMenuItem(value: reason, child: Text(reason));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedReason = value;
              });
            },
          ),

          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Submit Leave Request',
            icon: Icons.send_rounded,
            onPressed: () => _submitRequest(student, allRequests),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(MassLeaveRequest request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_note_outlined,
                color: AppTheme.primary,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatDate(request.leaveDate),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              StatusChip(status: request.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            request.reason,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${request.className} • Roll No. ${request.rollNumber}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
