import 'package:flutter/material.dart';

class TeacherLeaveRequestsScreen extends StatefulWidget {
  TeacherLeaveRequestsScreen({super.key});

  @override
  State<TeacherLeaveRequestsScreen> createState() =>
      _TeacherLeaveRequestsScreenState();
}

class _TeacherLeaveRequestsScreenState
    extends State<TeacherLeaveRequestsScreen> {
  static const Color _primary = Color(0xFF002366);
  static const Color _background = Color(0xFFF5F7FB);

  final TextEditingController _searchController = TextEditingController();

  final List<String> _leaveTypes = [
    'Sick Leave',
    'Casual Leave',
    'Emergency Leave',
    'Personal Leave',
    'Other',
  ];

  final List<String> _statuses = ['All', 'Pending', 'Approved', 'Rejected'];

  String _selectedStatus = 'All';
  String _selectedLeaveType = 'All';
  String _sortBy = 'Newest First';
  DateTimeRange? _dateRange;
  bool _isRefreshing = false;

  late List<_LeaveRequest> _requests;

  @override
  void initState() {
    super.initState();
    _requests = _createDummyRequests();
  }

  List<_LeaveRequest> _createDummyRequests() {
    final now = DateTime.now();

    return [
      _LeaveRequest(
        id: 'LR-2026-001',
        leaveType: 'Sick Leave',
        fromDate: now.add(const Duration(days: 2)),
        toDate: now.add(const Duration(days: 3)),
        reason: 'I am not feeling well and need rest.',
        handoverNotes: 'My class work has been shared with the substitute.',
        submittedAt: now.subtract(const Duration(days: 1)),
        status: 'Pending',
      ),
      _LeaveRequest(
        id: 'LR-2026-002',
        leaveType: 'Casual Leave',
        fromDate: now.subtract(const Duration(days: 8)),
        toDate: now.subtract(const Duration(days: 8)),
        reason: 'I have some important personal work.',
        handoverNotes: 'Lesson plan is available in the staff room.',
        submittedAt: now.subtract(const Duration(days: 12)),
        status: 'Approved',
        decisionAt: now.subtract(const Duration(days: 10)),
        adminRemarks: 'Your leave request has been approved.',
        reviewedBy: 'Admin',
      ),
      _LeaveRequest(
        id: 'LR-2026-003',
        leaveType: 'Emergency Leave',
        fromDate: now.add(const Duration(days: 5)),
        toDate: now.add(const Duration(days: 6)),
        reason: 'Family emergency requires my attention.',
        handoverNotes: 'Please assign my classes to another teacher.',
        submittedAt: now.subtract(const Duration(days: 2)),
        status: 'Rejected',
        decisionAt: now.subtract(const Duration(days: 1)),
        adminRemarks: 'Please provide additional supporting information.',
        reviewedBy: 'Admin',
      ),
      _LeaveRequest(
        id: 'LR-2026-004',
        leaveType: 'Personal Leave',
        fromDate: now.add(const Duration(days: 10)),
        toDate: now.add(const Duration(days: 10)),
        reason: 'I need one day off for personal commitments.',
        handoverNotes: 'Class notes have been prepared.',
        submittedAt: now.subtract(const Duration(days: 3)),
        status: 'Pending',
      ),
      _LeaveRequest(
        id: 'LR-2026-005',
        leaveType: 'Sick Leave',
        fromDate: now.subtract(const Duration(days: 20)),
        toDate: now.subtract(const Duration(days: 19)),
        reason: 'I was suffering from fever.',
        handoverNotes: 'Work was shared with the relevant teacher.',
        submittedAt: now.subtract(const Duration(days: 25)),
        status: 'Approved',
        decisionAt: now.subtract(const Duration(days: 23)),
        adminRemarks: 'Approved. Get well soon.',
        reviewedBy: 'Admin',
      ),
      _LeaveRequest(
        id: 'LR-2026-006',
        leaveType: 'Casual Leave',
        fromDate: now.add(const Duration(days: 15)),
        toDate: now.add(const Duration(days: 15)),
        reason: 'Personal appointment.',
        handoverNotes: 'No pending class work.',
        submittedAt: now.subtract(const Duration(hours: 8)),
        status: 'Pending',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _totalCount => _requests.length;

  int get _pendingCount =>
      _requests.where((request) => request.status == 'Pending').length;

  int get _approvedCount =>
      _requests.where((request) => request.status == 'Approved').length;

  int get _rejectedCount =>
      _requests.where((request) => request.status == 'Rejected').length;

  int _totalDays(_LeaveRequest request) {
    return request.toDate.difference(request.fromDate).inDays + 1;
  }

  List<_LeaveRequest> get _filteredRequests {
    final query = _searchController.text.trim().toLowerCase();

    final result = _requests.where((request) {
      final matchesSearch =
          query.isEmpty ||
          request.id.toLowerCase().contains(query) ||
          request.leaveType.toLowerCase().contains(query) ||
          request.reason.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == 'All' || request.status == _selectedStatus;

      final matchesType =
          _selectedLeaveType == 'All' ||
          request.leaveType == _selectedLeaveType;

      final matchesDate =
          _dateRange == null ||
          (!request.submittedAt.isBefore(_dateRange!.start) &&
              !request.submittedAt.isAfter(
                DateTime(
                  _dateRange!.end.year,
                  _dateRange!.end.month,
                  _dateRange!.end.day,
                  23,
                  59,
                  59,
                ),
              ));

      return matchesSearch && matchesStatus && matchesType && matchesDate;
    }).toList();

    if (_sortBy == 'Newest First') {
      result.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    } else if (_sortBy == 'Oldest First') {
      result.sort((a, b) => a.submittedAt.compareTo(b.submittedAt));
    } else {
      result.sort((a, b) {
        final aDate = a.updatedAt ?? a.submittedAt;
        final bDate = b.updatedAt ?? b.submittedAt;
        return bDate.compareTo(aDate);
      });
    }

    return result;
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

  String _dateRangeText(_LeaveRequest request) {
    if (request.fromDate.year == request.toDate.year &&
        request.fromDate.month == request.toDate.month &&
        request.fromDate.day == request.toDate.day) {
      return _formatDate(request.fromDate);
    }

    return '${_formatDate(request.fromDate)} – ${_formatDate(request.toDate)}';
  }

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

  Future<void> _refreshRequests() async {
    setState(() => _isRefreshing = true);

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    setState(() {
      _isRefreshing = false;
    });

    _showMessage('Leave requests refreshed.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = 'All';
      _selectedLeaveType = 'All';
      _sortBy = 'Newest First';
      _dateRange = null;
    });
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();

    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _dateRange,
      helpText: 'FILTER BY SUBMISSION DATE',
    );

    if (selected != null) {
      setState(() => _dateRange = selected);
    }
  }

  Future<void> _cancelRequest(_LeaveRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Leave Request?'),
        content: Text('Are you sure you want to cancel ${request.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Request'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _requests.removeWhere((item) => item.id == request.id);
      });
      _showMessage('Leave request cancelled successfully.');
    }
  }

  Future<void> _editRequest(_LeaveRequest request) async {
    final reasonController = TextEditingController(text: request.reason);
    final handoverController = TextEditingController(
      text: request.handoverNotes,
    );

    String selectedType = request.leaveType;
    DateTime fromDate = request.fromDate;
    DateTime toDate = request.toDate;

    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate(bool isFromDate) async {
              final initial = isFromDate ? fromDate : toDate;

              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2020),
                lastDate: DateTime(DateTime.now().year + 5),
              );

              if (picked == null) return;

              setDialogState(() {
                if (isFromDate) {
                  fromDate = picked;
                  if (toDate.isBefore(fromDate)) {
                    toDate = fromDate;
                  }
                } else {
                  toDate = picked;
                }
              });
            }

            return AlertDialog(
              title: const Text('Edit Leave Request'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          value: selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Leave Type',
                            border: OutlineInputBorder(),
                          ),
                          items: _leaveTypes.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => selectedType = value);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => pickDate(true),
                                child: Text('From\n${_formatDate(fromDate)}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => pickDate(false),
                                child: Text('To\n${_formatDate(toDate)}'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: reasonController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Reason',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a reason.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: handoverController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Handover Notes',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Duration: ${toDate.difference(fromDate).inDays + 1} day(s)',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _primary,
                          ),
                        ),
                        if (toDate.isBefore(fromDate))
                          const Text(
                            'To date cannot be before from date.',
                            style: TextStyle(color: Colors.red),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Discard'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    if (toDate.isBefore(fromDate)) return;

                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );

    if (updated == true && mounted) {
      setState(() {
        request.leaveType = selectedType;
        request.fromDate = fromDate;
        request.toDate = toDate;
        request.reason = reasonController.text.trim();
        request.handoverNotes = handoverController.text.trim();
        request.updatedAt = DateTime.now();
      });

      _showMessage('Leave request updated successfully.');
    }

    reasonController.dispose();
    handoverController.dispose();
  }

  void _showRequestDetails(_LeaveRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Leave Request Details',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _detailRow('Request ID', request.id),
                  _detailRow('Leave Type', request.leaveType),
                  _detailRow('Leave Dates', _dateRangeText(request)),
                  _detailRow('Duration', '${_totalDays(request)} day(s)'),
                  _detailRow('Submitted', _formatDate(request.submittedAt)),
                  _detailRow(
                    'Last Updated',
                    _formatDate(request.updatedAt ?? request.submittedAt),
                  ),
                  const Divider(height: 28),
                  const Text(
                    'Reason',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(request.reason),
                  const SizedBox(height: 16),
                  const Text(
                    'Handover Notes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    request.handoverNotes.isEmpty
                        ? 'No handover notes provided.'
                        : request.handoverNotes,
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Text(
                        'Current Status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      _statusBadge(request.status),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Request Tracking',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _timelineItem(
                    'Request Submitted',
                    _formatDate(request.submittedAt),
                    true,
                  ),
                  _timelineItem(
                    'Under Review',
                    request.status == 'Pending'
                        ? 'Awaiting admin decision'
                        : 'Reviewed by admin',
                    request.status != 'Pending',
                  ),
                  _timelineItem(
                    request.status == 'Pending'
                        ? 'Decision Pending'
                        : 'Request ${request.status}',
                    request.decisionAt == null
                        ? 'No final decision yet'
                        : _formatDate(request.decisionAt!),
                    request.status != 'Pending',
                    isLast: true,
                  ),
                  if (request.status != 'Pending') ...[
                    const Divider(height: 28),
                    const Text(
                      'Admin Response',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      request.adminRemarks?.isNotEmpty == true
                          ? request.adminRemarks!
                          : 'No remarks provided.',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Reviewed by: ${request.reviewedBy ?? 'Admin'}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineItem(
    String title,
    String subtitle,
    bool completed, {
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Icon(
                completed ? Icons.check_circle : Icons.radio_button_unchecked,
                color: completed ? Colors.green : Colors.orange,
                size: 20,
              ),
              if (!isLast)
                Container(width: 2, height: 34, color: Colors.grey.shade300),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _summaryCard(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(_LeaveRequest request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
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
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              _statusBadge(request.status),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            request.id,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.calendar_month, size: 17, color: _primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  _dateRangeText(request),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.timelapse, size: 17, color: _primary),
              const SizedBox(width: 7),
              Text(
                '${_totalDays(request)} day(s)',
                style: const TextStyle(fontSize: 13),
              ),
              const Spacer(),
              Text(
                'Submitted: ${_formatDate(request.submittedAt)}',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          if (request.status != 'Pending' && request.adminRemarks != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _statusColor(request.status).withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'Admin: ${request.adminRemarks}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
          const Divider(height: 24),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showRequestDetails(request),
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('Details'),
              ),
              if (request.status == 'Pending') ...[
                OutlinedButton.icon(
                  onPressed: () => _editRequest(request),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => _cancelRequest(request),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.close, size: 17),
                  label: const Text('Cancel'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search ID, leave type or reason...',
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Status',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: _statuses.map((status) {
              final selected = _selectedStatus == status;

              return ChoiceChip(
                label: Text(status),
                selected: selected,
                onSelected: (_) {
                  setState(() => _selectedStatus = status);
                },
                selectedColor: _primary.withValues(alpha: 0.13),
                labelStyle: TextStyle(
                  color: selected ? _primary : Colors.black87,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 430;

              final typeDropdown = DropdownButtonFormField<String>(
                value: _selectedLeaveType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Leave Type',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: ['All', ..._leaveTypes].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedLeaveType = value);
                  }
                },
              );

              final sortDropdown = DropdownButtonFormField<String>(
                value: _sortBy,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Sort By',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Newest First',
                    child: Text('Newest First'),
                  ),
                  DropdownMenuItem(
                    value: 'Oldest First',
                    child: Text('Oldest First'),
                  ),
                  DropdownMenuItem(
                    value: 'Recently Updated',
                    child: Text('Recently Updated'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sortBy = value);
                },
              );

              if (compact) {
                return Column(
                  children: [
                    typeDropdown,
                    const SizedBox(height: 10),
                    sortDropdown,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: typeDropdown),
                  const SizedBox(width: 10),
                  Expanded(child: sortDropdown),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _selectDateRange,
                icon: const Icon(Icons.date_range, size: 17),
                label: Text(
                  _dateRange == null
                      ? 'Submission Date'
                      : '${_formatDate(_dateRange!.start)} – ${_formatDate(_dateRange!.end)}',
                ),
              ),
              if (_dateRange != null)
                IconButton(
                  tooltip: 'Clear date filter',
                  onPressed: () => setState(() => _dateRange = null),
                  icon: const Icon(Icons.close),
                ),
              TextButton.icon(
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

  Widget _buildEmptyState() {
    final hasFilters =
        _searchController.text.isNotEmpty ||
        _selectedStatus != 'All' ||
        _selectedLeaveType != 'All' ||
        _dateRange != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.inbox_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            hasFilters ? 'No matching requests found' : 'No leave requests yet',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Try changing or clearing your filters.'
                : 'Your submitted leave applications will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          if (hasFilters) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleRequests = _filteredRequests;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Leave Requests',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isRefreshing ? null : _refreshRequests,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshRequests,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth > 800 ? 28.0 : 16.0;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                20,
                horizontalPadding,
                30,
              ),
              children: [
                const Text(
                  'My Leave History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Track and manage your submitted leave applications.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: constraints.maxWidth > 650 ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: constraints.maxWidth > 650 ? 1.8 : 1.65,
                  children: [
                    _summaryCard(
                      'Total Requests',
                      _totalCount,
                      Icons.description_outlined,
                      _primary,
                    ),
                    _summaryCard(
                      'Pending',
                      _pendingCount,
                      Icons.hourglass_top,
                      Colors.orange,
                    ),
                    _summaryCard(
                      'Approved',
                      _approvedCount,
                      Icons.check_circle_outline,
                      Colors.green,
                    ),
                    _summaryCard(
                      'Rejected',
                      _rejectedCount,
                      Icons.cancel_outlined,
                      Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Search & Filters',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildFilters(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Request History',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${visibleRequests.length} found',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (visibleRequests.isEmpty)
                  _buildEmptyState()
                else
                  ...visibleRequests.map(_buildRequestCard),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LeaveRequest {
  _LeaveRequest({
    required this.id,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.handoverNotes,
    required this.submittedAt,
    required this.status,
    this.decisionAt,
    this.adminRemarks,
    this.reviewedBy,
    this.updatedAt,
  });

  final String id;
  String leaveType;
  DateTime fromDate;
  DateTime toDate;
  String reason;
  String handoverNotes;
  final DateTime submittedAt;
  String status;
  DateTime? decisionAt;
  String? adminRemarks;
  String? reviewedBy;
  DateTime? updatedAt;
}
