import 'package:flutter/material.dart';

class TeacherApplyLeaveScreen extends StatefulWidget {
  const TeacherApplyLeaveScreen({super.key});

  @override
  State<TeacherApplyLeaveScreen> createState() =>
      _TeacherApplyLeaveScreenState();
}

class _TeacherApplyLeaveScreenState extends State<TeacherApplyLeaveScreen> {
  // --------------------------------------------------
  // THEME
  // --------------------------------------------------

  static const Color primaryColor = Color(0xFF002366);
  static const Color secondaryColor = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color borderColor = Color(0xFFE5EAF2);

  // --------------------------------------------------
  // FORM CONTROLLERS
  // --------------------------------------------------

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _reasonController = TextEditingController();

  final TextEditingController _handoverController = TextEditingController();

  final TextEditingController _searchController = TextEditingController();

  String _selectedLeaveType = 'Casual Leave';

  DateTime? _fromDate;
  DateTime? _toDate;

  String? _attachedFileName;

  bool _isEditing = false;
  int? _editingRequestId;

  // --------------------------------------------------
  // HISTORY FILTERS
  // --------------------------------------------------

  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Pending', 'Approved', 'Rejected'];

  // --------------------------------------------------
  // DUMMY LEAVE DATA
  // --------------------------------------------------

  final List<_LeaveRecord> _leaveRequests = [
    _LeaveRecord(
      id: 1,
      leaveType: 'Sick Leave',
      fromDate: DateTime(2027, 1, 12),
      toDate: DateTime(2027, 1, 13),
      reason: 'Medical checkup required.',
      handoverNotes: 'Class work shared with another teacher.',
      status: 'Pending',
      appliedDate: DateTime(2026, 12, 27),
    ),
    _LeaveRecord(
      id: 2,
      leaveType: 'Casual Leave',
      fromDate: DateTime(2027, 1, 5),
      toDate: DateTime(2027, 1, 5),
      reason: 'Personal work.',
      handoverNotes: 'Lesson plan prepared.',
      status: 'Approved',
      appliedDate: DateTime(2026, 12, 20),
      adminRemarks: 'Your leave has been approved.',
    ),
    _LeaveRecord(
      id: 3,
      leaveType: 'Personal Leave',
      fromDate: DateTime(2026, 12, 20),
      toDate: DateTime(2026, 12, 20),
      reason: 'Family commitment.',
      handoverNotes: '',
      status: 'Rejected',
      appliedDate: DateTime(2026, 12, 15),
      adminRemarks: 'Please select another date.',
    ),
    _LeaveRecord(
      id: 4,
      leaveType: 'Emergency Leave',
      fromDate: DateTime(2027, 1, 20),
      toDate: DateTime(2027, 1, 21),
      reason: 'Urgent family matter.',
      handoverNotes: 'Class assignments are ready.',
      status: 'Pending',
      appliedDate: DateTime(2026, 12, 28),
    ),
  ];

  // --------------------------------------------------
  // LEAVE TYPES
  // --------------------------------------------------

  final List<String> _leaveTypes = [
    'Casual Leave',
    'Sick Leave',
    'Emergency Leave',
    'Personal Leave',
    'Unpaid Leave',
  ];

  // --------------------------------------------------
  // CALCULATIONS
  // --------------------------------------------------

  int get _totalLeaveDays {
    if (_fromDate == null || _toDate == null) {
      return 0;
    }

    return _toDate!.difference(_fromDate!).inDays + 1;
  }

  int get _totalRequests => _leaveRequests.length;

  int get _pendingRequests =>
      _leaveRequests.where((e) => e.status == 'Pending').length;

  int get _approvedRequests =>
      _leaveRequests.where((e) => e.status == 'Approved').length;

  int get _rejectedRequests =>
      _leaveRequests.where((e) => e.status == 'Rejected').length;

  List<_LeaveRecord> get _filteredRequests {
    List<_LeaveRecord> result = List.from(_leaveRequests);

    if (_selectedFilter != 'All') {
      result = result.where((e) => e.status == _selectedFilter).toList();
    }

    final query = _searchController.text.trim().toLowerCase();

    if (query.isNotEmpty) {
      result = result.where((e) {
        return e.leaveType.toLowerCase().contains(query) ||
            e.reason.toLowerCase().contains(query) ||
            e.status.toLowerCase().contains(query);
      }).toList();
    }

    result.sort((a, b) => b.appliedDate.compareTo(a.appliedDate));

    return result;
  }

  // --------------------------------------------------
  // DATE HELPERS
  // --------------------------------------------------

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDateRange(DateTime from, DateTime to) {
    if (_dateOnly(from) == _dateOnly(to)) {
      return _formatDate(from);
    }

    return '${_formatDate(from)} - ${_formatDate(to)}';
  }

  // --------------------------------------------------
  // DATE PICKERS
  // --------------------------------------------------

  Future<void> _selectFromDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: 'Select Leave Start Date',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _fromDate = picked;

      if (_toDate != null && _toDate!.isBefore(picked)) {
        _toDate = picked;
      }
    });
  }

  Future<void> _selectToDate() async {
    final now = DateTime.now();

    if (_fromDate == null) {
      _showMessage('Please select From Date first.');
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? _fromDate!,
      firstDate: _fromDate!,
      lastDate: DateTime(now.year + 5),
      helpText: 'Select Leave End Date',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _toDate = picked;
    });
  }

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  bool _hasOverlappingLeave() {
    if (_fromDate == null || _toDate == null) {
      return false;
    }

    for (final request in _leaveRequests) {
      if (_isEditing && request.id == _editingRequestId) {
        continue;
      }

      if (request.status == 'Rejected') {
        continue;
      }

      final existingStart = _dateOnly(request.fromDate);
      final existingEnd = _dateOnly(request.toDate);

      final newStart = _dateOnly(_fromDate!);
      final newEnd = _dateOnly(_toDate!);

      final overlaps =
          !newStart.isAfter(existingEnd) && !newEnd.isBefore(existingStart);

      if (overlaps) {
        return true;
      }
    }

    return false;
  }

  String? _validateReason(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter leave reason.';
    }

    if (value.trim().length < 5) {
      return 'Reason must contain at least 5 characters.';
    }

    return null;
  }

  // --------------------------------------------------
  // SUBMIT REQUEST
  // --------------------------------------------------

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_fromDate == null || _toDate == null) {
      _showMessage('Please select both leave dates.');
      return;
    }

    if (_dateOnly(_fromDate!).isBefore(_dateOnly(DateTime.now())) &&
        !_isEditing) {
      _showMessage('Past dates cannot be selected.');
      return;
    }

    if (_toDate!.isBefore(_fromDate!)) {
      _showMessage('To Date cannot be before From Date.');
      return;
    }

    if (_hasOverlappingLeave()) {
      _showMessage(
        'These dates overlap with another pending or approved leave request.',
      );
      return;
    }

    final isUpdate = _isEditing;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isUpdate ? 'Update Leave Request?' : 'Submit Leave Request?',
          ),
          content: Text(
            isUpdate
                ? 'Are you sure you want to update this leave request?'
                : 'Submit $_selectedLeaveType for $_totalLeaveDays day(s)?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Go Back'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(isUpdate ? 'Update' : 'Submit'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      if (_isEditing) {
        final index = _leaveRequests.indexWhere(
          (e) => e.id == _editingRequestId,
        );

        if (index != -1) {
          final oldRecord = _leaveRequests[index];

          _leaveRequests[index] = _LeaveRecord(
            id: oldRecord.id,
            leaveType: _selectedLeaveType,
            fromDate: _fromDate!,
            toDate: _toDate!,
            reason: _reasonController.text.trim(),
            handoverNotes: _handoverController.text.trim(),
            status: 'Pending',
            appliedDate: oldRecord.appliedDate,
            adminRemarks: null,
          );
        }
      } else {
        final newId = _leaveRequests.isEmpty
            ? 1
            : _leaveRequests.map((e) => e.id).reduce((a, b) => a > b ? a : b) +
                  1;

        _leaveRequests.insert(
          0,
          _LeaveRecord(
            id: newId,
            leaveType: _selectedLeaveType,
            fromDate: _fromDate!,
            toDate: _toDate!,
            reason: _reasonController.text.trim(),
            handoverNotes: _handoverController.text.trim(),
            status: 'Pending',
            appliedDate: DateTime.now(),
          ),
        );
      }

      _clearForm();
      _selectedFilter = 'All';
    });

    _showMessage(
      isUpdate
          ? 'Leave request updated successfully.'
          : 'Leave request submitted successfully.',
    );
  }

  // --------------------------------------------------
  // RESET FORM
  // --------------------------------------------------

  void _clearForm() {
    _formKey.currentState?.reset();

    _reasonController.clear();
    _handoverController.clear();

    _selectedLeaveType = 'Casual Leave';
    _fromDate = null;
    _toDate = null;
    _attachedFileName = null;

    _isEditing = false;
    _editingRequestId = null;
  }

  void _resetForm() {
    setState(() {
      _clearForm();
    });
  }

  // --------------------------------------------------
  // EDIT REQUEST
  // --------------------------------------------------

  void _editRequest(_LeaveRecord request) {
    if (request.status != 'Pending') return;

    setState(() {
      _isEditing = true;
      _editingRequestId = request.id;

      _selectedLeaveType = request.leaveType;
      _fromDate = request.fromDate;
      _toDate = request.toDate;

      _reasonController.text = request.reason;
      _handoverController.text = request.handoverNotes;
    });

    _showMessage('Request loaded into the form for editing.');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          _formKey.currentContext!,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // --------------------------------------------------
  // CANCEL REQUEST
  // --------------------------------------------------

  Future<void> _cancelRequest(_LeaveRecord request) async {
    if (request.status != 'Pending') return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Leave Request?'),
          content: const Text(
            'Are you sure you want to cancel this pending leave request?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('No'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Cancel Request'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _leaveRequests.removeWhere((e) => e.id == request.id);
    });

    _showMessage('Leave request cancelled.');
  }

  // --------------------------------------------------
  // ATTACHMENT UI
  // --------------------------------------------------

  void _attachDocument() {
    // UI demo only. Actual file picking needs a file-picker package.
    setState(() {
      _attachedFileName = 'supporting_document.pdf';
    });

    _showMessage('Demo attachment added. Actual file upload is not enabled.');
  }

  void _removeAttachment() {
    setState(() {
      _attachedFileName = null;
    });
  }

  // --------------------------------------------------
  // SNACKBAR
  // --------------------------------------------------

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  // --------------------------------------------------
  // STATUS HELPERS
  // --------------------------------------------------

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle_outline;
      case 'Rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.pending_outlined;
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Apply Leave',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              setState(() {});
              _showMessage('Screen refreshed.');
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth > 900 ? 32.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 22),
                      _buildSummarySection(),
                      const SizedBox(height: 26),
                      _buildApplicationForm(),
                      const SizedBox(height: 30),
                      _buildHistorySection(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.event_available,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Teacher Leave Portal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Welcome, Muhammad Hamza',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Submit and manage your leave requests.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SUMMARY SECTION
  // --------------------------------------------------

  Widget _buildSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Leave Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: secondaryColor,
          ),
        ),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 650 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: [
            _buildSummaryCard(
              title: 'Total Requests',
              value: _totalRequests.toString(),
              icon: Icons.folder_open,
              color: Colors.blue,
            ),
            _buildSummaryCard(
              title: 'Pending',
              value: _pendingRequests.toString(),
              icon: Icons.access_time,
              color: Colors.orange,
            ),
            _buildSummaryCard(
              title: 'Approved',
              value: _approvedRequests.toString(),
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
            _buildSummaryCard(
              title: 'Rejected',
              value: _rejectedRequests.toString(),
              icon: Icons.cancel_outlined,
              color: Colors.red,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            height: 39,
            width: 39,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // APPLICATION FORM
  // --------------------------------------------------

  Widget _buildApplicationForm() {
    return Container(
      key: _formKey,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Leave Application',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_isEditing)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Editing Request',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Fill in the details below to request leave.',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 22),

            _buildFieldLabel('Leave Type'),
            DropdownButtonFormField<String>(
              value: _selectedLeaveType,
              isExpanded: true,
              decoration: _inputDecoration(
                hint: 'Select Leave Type',
                prefixIcon: Icons.category_outlined,
              ),
              items: _leaveTypes.map((type) {
                return DropdownMenuItem<String>(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedLeaveType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 18),
            _buildFieldLabel('Leave Duration'),

            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 500;

                final fromField = _buildDateField(
                  label: 'From Date',
                  date: _fromDate,
                  onTap: _selectFromDate,
                );

                final toField = _buildDateField(
                  label: 'To Date',
                  date: _toDate,
                  onTap: _selectToDate,
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: fromField),
                      const SizedBox(width: 14),
                      Expanded(child: toField),
                    ],
                  );
                }

                return Column(
                  children: [fromField, const SizedBox(height: 14), toField],
                );
              },
            ),

            const SizedBox(height: 14),
            _buildDurationCard(),

            if (_hasOverlappingLeave()) ...[
              const SizedBox(height: 12),
              _buildWarning(
                'Selected dates overlap with another pending or approved request.',
              ),
            ],

            const SizedBox(height: 20),
            _buildFieldLabel('Reason for Leave'),
            TextFormField(
              controller: _reasonController,
              maxLines: 4,
              minLines: 3,
              validator: _validateReason,
              decoration: _inputDecoration(
                hint: 'Explain why you need leave...',
                prefixIcon: Icons.edit_note,
              ).copyWith(alignLabelWithHint: true),
            ),

            const SizedBox(height: 18),
            _buildFieldLabel('Handover Notes (Optional)'),
            TextFormField(
              controller: _handoverController,
              maxLines: 3,
              minLines: 2,
              decoration: _inputDecoration(
                hint: 'Mention class work or handover arrangements...',
                prefixIcon: Icons.assignment_outlined,
              ).copyWith(alignLabelWithHint: true),
            ),

            const SizedBox(height: 18),
            _buildFieldLabel('Supporting Document (Optional)'),
            _buildAttachmentField(),

            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _resetForm,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _submitRequest,
                        icon: Icon(
                          _isEditing ? Icons.save_outlined : Icons.send,
                        ),
                        label: Text(
                          _isEditing ? 'Update Request' : 'Submit Request',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FIELD LABEL
  // --------------------------------------------------

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: secondaryColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // INPUT DECORATION
  // --------------------------------------------------

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
      prefixIcon: Icon(prefixIcon, color: primaryColor, size: 20),
      filled: true,
      fillColor: const Color(0xFFFAFBFD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  // --------------------------------------------------
  // DATE FIELD
  // --------------------------------------------------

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
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFBFD),
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    date == null ? 'Select date' : _formatDate(date),
                    style: TextStyle(
                      color: date == null ? Colors.black38 : Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.black45),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // DURATION CARD
  // --------------------------------------------------

  Widget _buildDurationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFD8E4FF)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timelapse, color: primaryColor, size: 25),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Leave Days',
                  style: TextStyle(
                    color: secondaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Automatically calculated',
                  style: TextStyle(color: Colors.black54, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            _totalLeaveDays.toString(),
            style: const TextStyle(
              color: primaryColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 5),
          const Text(
            'Days',
            style: TextStyle(
              color: primaryColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // WARNING
  // --------------------------------------------------

  Widget _buildWarning(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: 21,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.brown, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ATTACHMENT FIELD
  // --------------------------------------------------

  Widget _buildAttachmentField() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFD),
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: _attachedFileName == null
          ? Row(
              children: [
                const Icon(Icons.attach_file, color: primaryColor),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Attach medical certificate or document',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
                TextButton(
                  onPressed: _attachDocument,
                  child: const Text('Browse'),
                ),
              ],
            )
          : Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 25),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _attachedFileName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove attachment',
                  onPressed: _removeAttachment,
                  icon: const Icon(Icons.close, color: Colors.red),
                ),
              ],
            ),
    );
  }

  // --------------------------------------------------
  // HISTORY SECTION
  // --------------------------------------------------

  Widget _buildHistorySection() {
    final requests = _filteredRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'My Leave History',
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${requests.length} Records',
                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        _buildHistorySearch(),
        const SizedBox(height: 13),
        _buildHistoryFilters(),
        const SizedBox(height: 16),

        if (requests.isEmpty)
          _buildEmptyHistory()
        else
          ...requests.map((request) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: _buildLeaveHistoryCard(request),
            );
          }),
      ],
    );
  }

  // --------------------------------------------------
  // HISTORY SEARCH
  // --------------------------------------------------

  Widget _buildHistorySearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) {
        setState(() {});
      },
      decoration: InputDecoration(
        hintText: 'Search by leave type, reason or status...',
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 12),
        prefixIcon: const Icon(Icons.search, color: primaryColor),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: primaryColor),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HISTORY FILTERS
  // --------------------------------------------------

  Widget _buildHistoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              selectedColor: primaryColor,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(color: selected ? primaryColor : borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  // --------------------------------------------------
  // LEAVE HISTORY CARD
  // --------------------------------------------------

  Widget _buildLeaveHistoryCard(_LeaveRecord request) {
    final statusColor = _statusColor(request.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.leaveType,
                  style: const TextStyle(
                    color: secondaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _buildStatusBadge(request.status),
            ],
          ),

          const SizedBox(height: 13),

          _buildHistoryInfo(
            Icons.calendar_today_outlined,
            _formatDateRange(request.fromDate, request.toDate),
          ),
          const SizedBox(height: 8),
          _buildHistoryInfo(
            Icons.timelapse,
            '${request.toDate.difference(request.fromDate).inDays + 1} Day(s)',
          ),
          const SizedBox(height: 8),
          _buildHistoryInfo(
            Icons.access_time,
            'Applied: ${_formatDate(request.appliedDate)}',
          ),

          const SizedBox(height: 13),
          const Divider(height: 1, color: borderColor),
          const SizedBox(height: 12),

          const Text(
            'Reason',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            request.reason,
            style: const TextStyle(color: Colors.black87, fontSize: 13),
          ),

          if (request.adminRemarks != null &&
              request.adminRemarks!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Remarks',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.adminRemarks!,
                    style: const TextStyle(color: Colors.black87, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRequestDetails(request),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: const BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    textStyle: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
              if (request.status == 'Pending') ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Edit request',
                  onPressed: () => _editRequest(request),
                  icon: const Icon(Icons.edit_outlined, color: primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFEAF0FF),
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  tooltip: 'Cancel request',
                  onPressed: () => _cancelRequest(request),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEEEE),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // HISTORY INFO
  // --------------------------------------------------

  Widget _buildHistoryInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.black45, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // STATUS BADGE
  // --------------------------------------------------

  Widget _buildStatusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(status), color: color, size: 14),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY HISTORY
  // --------------------------------------------------

  Widget _buildEmptyHistory() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'No Leave Requests Found',
            style: TextStyle(
              color: secondaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Try changing your filters or search keywords.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REQUEST DETAILS DIALOG
  // --------------------------------------------------

  void _showRequestDetails(_LeaveRecord request) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              const Expanded(
                child: Text(
                  'Leave Details',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildStatusBadge(request.status),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailRow('Leave Type', request.leaveType),
                _detailRow('From Date', _formatDate(request.fromDate)),
                _detailRow('To Date', _formatDate(request.toDate)),
                _detailRow(
                  'Total Days',
                  '${request.toDate.difference(request.fromDate).inDays + 1}',
                ),
                _detailRow('Applied Date', _formatDate(request.appliedDate)),
                _detailRow('Reason', request.reason),
                _detailRow(
                  'Handover Notes',
                  request.handoverNotes.isEmpty
                      ? 'Not provided'
                      : request.handoverNotes,
                ),
                if (request.adminRemarks != null)
                  _detailRow('Admin Remarks', request.adminRemarks!),
              ],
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

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.black87, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _reasonController.dispose();
    _handoverController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

// ======================================================
// LEAVE RECORD MODEL
// ======================================================

class _LeaveRecord {
  final int id;
  final String leaveType;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;
  final String handoverNotes;
  final String status;
  final DateTime appliedDate;
  final String? adminRemarks;

  _LeaveRecord({
    required this.id,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.handoverNotes,
    required this.status,
    required this.appliedDate,
    this.adminRemarks,
  });
}
