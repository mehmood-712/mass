import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

// ============================================================
// ADMIN APPROVALS SCREEN
// ============================================================

class AdminApprovalsScreen extends StatefulWidget {
  const AdminApprovalsScreen({super.key});

  @override
  State<AdminApprovalsScreen> createState() => _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState extends State<AdminApprovalsScreen> {
  // ============================================================
  // 1. SCREEN STATE AND CONTROLLERS
  // ============================================================

  int _selectedIndex = 0;

  final TextEditingController _searchController = TextEditingController();

  final TextEditingController _rejectionController = TextEditingController();

  final TextEditingController _reviewNoteController = TextEditingController();

  String _selectedTypeFilter = 'All';
  String _selectedStatusFilter = 'All';
  String _sortBy = 'Newest';
  DateTime? _selectedDate;

  bool _isLoading = false;
  bool _hasError = false;

  static const String _adminName = 'MASS Admin';

  // ============================================================
  // 2. REQUEST CATEGORIES AND OPTIONS
  // ============================================================

  final List<String> _requestTypes = const [
    'Student Leave',
    'Teacher Leave',
    'Attendance Correction',
    'Student Profile Update',
    'Other',
  ];

  final List<String> _statusOptions = const [
    'All',
    'Pending',
    'Approved',
    'Rejected',
  ];

  // ============================================================
  // 3. MOCK REQUEST DATA
  // ============================================================

  final List<_AdminRequest> _requests = [
    _AdminRequest(
      id: 'REQ-001',
      applicantName: 'Hamza Yousaf',
      applicantId: 'MASS-01-01-2025-001',
      applicantRole: 'Student',
      type: 'Student Leave',
      submittedAt: DateTime(2026, 12, 24, 9, 30),
      reason: 'I am not feeling well and need rest.',
      leaveStart: DateTime(2026, 12, 28),
      leaveEnd: DateTime(2026, 12, 29),
      attachmentName: 'Medical Certificate.pdf',
    ),
    _AdminRequest(
      id: 'REQ-002',
      applicantName: 'Ayesha Siddiqua',
      applicantId: 'TCH-001',
      applicantRole: 'Teacher',
      type: 'Teacher Leave',
      submittedAt: DateTime(2026, 12, 23, 11, 15),
      reason: 'Requesting leave due to a family event.',
      leaveStart: DateTime(2026, 12, 30),
      leaveEnd: DateTime(2026, 12, 30),
    ),
    _AdminRequest(
      id: 'REQ-003',
      applicantName: 'Aiman Siddiqui',
      applicantId: 'MASS-01-01-2025-002',
      applicantRole: 'Student',
      type: 'Attendance Correction',
      submittedAt: DateTime(2026, 12, 22, 10, 20),
      reason:
          'I was present in class but my attendance '
          'was marked absent.',
      attendanceDate: DateTime(2026, 12, 21),
    ),
    _AdminRequest(
      id: 'REQ-004',
      applicantName: 'Abdullah Qureshi',
      applicantId: 'MASS-01-01-2025-003',
      applicantRole: 'Student',
      type: 'Student Profile Update',
      submittedAt: DateTime(2026, 12, 21, 8, 45),
      reason: 'Please update my parent contact number.',
    ),
    _AdminRequest(
      id: 'REQ-005',
      applicantName: 'Usman Ghani',
      applicantId: 'TCH-002',
      applicantRole: 'Teacher',
      type: 'Other',
      submittedAt: DateTime(2026, 12, 20, 13, 10),
      reason: 'Request for a timetable adjustment.',
    ),
    _AdminRequest(
      id: 'REQ-006',
      applicantName: 'Fatima Zahra',
      applicantId: 'TCH-003',
      applicantRole: 'Teacher',
      type: 'Teacher Leave',
      submittedAt: DateTime(2026, 12, 19, 9, 0),
      reason: 'Requesting one day leave.',
      leaveStart: DateTime(2026, 12, 27),
      leaveEnd: DateTime(2026, 12, 27),
      status: 'Approved',
      reviewerName: 'MASS Admin',
      decisionAt: DateTime(2026, 12, 19, 14, 30),
      reviewNote: 'Approved after reviewing the request.',
    ),
    _AdminRequest(
      id: 'REQ-007',
      applicantName: 'Bilal Ahmed',
      applicantId: 'MASS-01-01-2025-004',
      applicantRole: 'Student',
      type: 'Student Leave',
      submittedAt: DateTime(2026, 12, 18, 12, 0),
      reason: 'Requesting leave for personal reasons.',
      leaveStart: DateTime(2026, 12, 25),
      leaveEnd: DateTime(2026, 12, 26),
      status: 'Rejected',
      reviewerName: 'MASS Admin',
      decisionAt: DateTime(2026, 12, 18, 15, 0),
      rejectionReason: 'Please provide supporting details.',
    ),
    _AdminRequest(
      id: 'REQ-008',
      applicantName: 'Zainab Noor',
      applicantId: 'MASS-01-01-2025-005',
      applicantRole: 'Student',
      type: 'Attendance Correction',
      submittedAt: DateTime(2026, 12, 17, 10, 0),
      reason: 'My attendance record needs correction.',
      attendanceDate: DateTime(2026, 12, 16),
    ),
  ];

  // ============================================================
  // 4. LIFECYCLE
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    _rejectionController.dispose();
    _reviewNoteController.dispose();
    super.dispose();
  }

  // ============================================================
  // 5. REQUEST COUNTS AND FILTERING
  // ============================================================

  int get _totalRequests => _requests.length;

  int get _pendingCount => _requests.where((r) => r.status == 'Pending').length;

  int get _approvedCount =>
      _requests.where((r) => r.status == 'Approved').length;

  int get _rejectedCount =>
      _requests.where((r) => r.status == 'Rejected').length;

  List<_AdminRequest> get _filteredRequests {
    List<_AdminRequest> result = _requests.where((request) {
      // Bottom navigation category filtering.
      bool matchesTab = true;

      if (_selectedIndex == 0) {
        matchesTab =
            request.type == 'Student Leave' || request.type == 'Teacher Leave';
      } else if (_selectedIndex == 1) {
        matchesTab = request.type == 'Attendance Correction';
      } else if (_selectedIndex == 2) {
        matchesTab = request.type == 'Student Profile Update';
      } else if (_selectedIndex == 3) {
        matchesTab =
            request.applicantRole == 'Teacher' &&
            (request.type == 'Teacher Leave' || request.type == 'Other');
      }

      // Search by applicant name, request ID and applicant ID.
      final query = _searchController.text.trim().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          request.applicantName.toLowerCase().contains(query) ||
          request.id.toLowerCase().contains(query) ||
          request.applicantId.toLowerCase().contains(query);

      // Request type filter.
      final matchesType =
          _selectedTypeFilter == 'All' || request.type == _selectedTypeFilter;

      // Status filter.
      final matchesStatus =
          _selectedStatusFilter == 'All' ||
          request.status == _selectedStatusFilter;

      // Submission date filter.
      final matchesDate =
          _selectedDate == null ||
          (request.submittedAt.year == _selectedDate!.year &&
              request.submittedAt.month == _selectedDate!.month &&
              request.submittedAt.day == _selectedDate!.day);

      return matchesTab &&
          matchesSearch &&
          matchesType &&
          matchesStatus &&
          matchesDate;
    }).toList();

    // Newest / Oldest sorting.
    result.sort((a, b) {
      final comparison = a.submittedAt.compareTo(b.submittedAt);
      return _sortBy == 'Newest' ? -comparison : comparison;
    });

    return result;
  }

  // ============================================================
  // 6. MAIN SCREEN AND BOTTOM NAVIGATION
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Review Requests'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: _hasError
          ? _buildErrorState()
          : _isLoading
          ? _buildLoadingState()
          : RefreshIndicator(
              onRefresh: _refreshRequests,
              child: _buildMainContent(),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surface,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            _resetFilters();
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note_outlined),
            activeIcon: Icon(Icons.event_note),
            label: 'Leave',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            activeIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts_outlined),
            activeIcon: Icon(Icons.manage_accounts),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Teacher',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 7. MAIN CONTENT
  // ============================================================

  Widget _buildMainContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverviewCards(),
          const SizedBox(height: 22),
          _buildCategoryInformation(),
          const SizedBox(height: 22),
          _buildSearchAndFilters(),
          const SizedBox(height: 18),
          _buildRequestList(),
        ],
      ),
    );
  }

  // ============================================================
  // 8. DASHBOARD OVERVIEW CARDS
  // ============================================================

  Widget _buildOverviewCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Request Overview',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _buildSummaryCard(
              'Total Requests',
              _totalRequests,
              Icons.inbox_outlined,
              AppTheme.primary,
            ),
            _buildSummaryCard(
              'Pending',
              _pendingCount,
              Icons.pending_actions,
              Colors.orange,
            ),
            _buildSummaryCard(
              'Approved',
              _approvedCount,
              Icons.check_circle_outline,
              Colors.green,
            ),
            _buildSummaryCard(
              'Rejected',
              _rejectedCount,
              Icons.cancel_outlined,
              Colors.red,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    );
  }

  // ============================================================
  // 9. REQUEST CATEGORY INFORMATION
  // ============================================================

  Widget _buildCategoryInformation() {
    final categories = [
      ('Student Leave', Icons.person_outline),
      ('Teacher Leave', Icons.school_outlined),
      ('Attendance Correction', Icons.fact_check_outlined),
      ('Student Profile Update', Icons.manage_accounts_outlined),
      ('Other', Icons.more_horiz),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Request Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(category.$2, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    category.$1,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ============================================================
  // 10. SEARCH, FILTERS AND SORTING
  // ============================================================

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Search & Filters',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Search field.
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search name, Request ID or Student/Teacher ID',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.clear),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Request type filter.
          _buildDropdown(
            label: 'Request Type',
            value: _selectedTypeFilter,
            options: ['All', ..._requestTypes],
            onChanged: (value) {
              setState(() => _selectedTypeFilter = value);
            },
          ),
          const SizedBox(height: 10),

          // Status filter.
          _buildDropdown(
            label: 'Request Status',
            value: _selectedStatusFilter,
            options: _statusOptions,
            onChanged: (value) {
              setState(() => _selectedStatusFilter = value);
            },
          ),
          const SizedBox(height: 10),

          // Sorting.
          _buildDropdown(
            label: 'Sort By',
            value: _sortBy,
            options: const ['Newest', 'Oldest'],
            onChanged: (value) {
              setState(() => _sortBy = value);
            },
          ),
          const SizedBox(height: 12),

          // Date filter and reset.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _pickSubmissionDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _selectedDate == null
                      ? 'Filter by Date'
                      : _formatDate(_selectedDate!),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(_resetFilters);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Filters'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_filteredRequests.length} request(s) found',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      items: options.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(option, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }

  Future<void> _pickSubmissionDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selected != null && mounted) {
      setState(() => _selectedDate = selected);
    }
  }

  void _resetFilters() {
    _searchController.clear();
    _selectedTypeFilter = 'All';
    _selectedStatusFilter = 'All';
    _sortBy = 'Newest';
    _selectedDate = null;
  }

  // ============================================================
  // 11. REQUEST LIST AND EMPTY STATES
  // ============================================================

  Widget _buildRequestList() {
    final requests = _filteredRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Requests',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          _buildEmptyState()
        else
          ...requests.map(_buildRequestCard),
      ],
    );
  }

  Widget _buildEmptyState() {
    final noRequests = _requests.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(
            noRequests ? Icons.inbox_outlined : Icons.search_off,
            size: 48,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            noRequests ? 'No Requests Available' : 'No Matching Requests',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            noRequests
                ? 'New requests will appear here.'
                : 'Try changing your search or filters.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          if (!noRequests) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(_resetFilters),
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // 12. REQUEST CARD
  // ============================================================

  Widget _buildRequestCard(_AdminRequest request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primary.withValues(alpha: 0.10),
                child: Icon(
                  request.applicantRole == 'Teacher'
                      ? Icons.school_outlined
                      : Icons.person_outline,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.applicantName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${request.id} • ${request.applicantId}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(request.status),
            ],
          ),
          const SizedBox(height: 13),
          _buildInfoLine(Icons.category_outlined, request.type),
          _buildInfoLine(
            Icons.calendar_today_outlined,
            'Submitted: ${_formatDateTime(request.submittedAt)}',
          ),
          const SizedBox(height: 8),
          Text(
            request.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showRequestDetails(request),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Details'),
              ),
              if (request.status == 'Pending') ...[
                ElevatedButton.icon(
                  onPressed: () => _confirmApproval(request),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showRejectionDialog(request),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Reject'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppTheme.textSecondary),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 13. STATUS BADGES
  // ============================================================

  Widget _buildStatusBadge(String status) {
    Color color;

    switch (status) {
      case 'Approved':
        color = Colors.green;
        break;
      case 'Rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  // ============================================================
  // 14. REQUEST DETAILS
  // ============================================================

  void _showRequestDetails(_AdminRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Request Details'),
          content: SizedBox(
            width: 430,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow('Request ID', request.id),
                  _detailRow('Applicant', request.applicantName),
                  _detailRow('Applicant ID', request.applicantId),
                  _detailRow('Role', request.applicantRole),
                  _detailRow('Request Type', request.type),
                  _detailRow(
                    'Submission Date',
                    _formatDateTime(request.submittedAt),
                  ),
                  _detailRow('Status', request.status),
                  const Divider(height: 22),
                  const Text(
                    'Reason / Description',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(request.reason),
                  if (request.leaveStart != null) ...[
                    const SizedBox(height: 12),
                    _detailRow('Leave Start', _formatDate(request.leaveStart!)),
                    _detailRow('Leave End', _formatDate(request.leaveEnd!)),
                  ],
                  if (request.attendanceDate != null) ...[
                    const SizedBox(height: 12),
                    _detailRow(
                      'Attendance Date',
                      _formatDate(request.attendanceDate!),
                    ),
                  ],
                  const Divider(height: 22),
                  const Text(
                    'Supporting Documents',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  if (request.attachmentName != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.attach_file),
                      title: Text(request.attachmentName!),
                      subtitle: const Text('Mock attachment placeholder'),
                    )
                  else
                    const Text(
                      'No attachment provided.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  const Divider(height: 22),
                  _buildHistorySection(request),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            if (request.status == 'Pending')
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _showReviewNoteDialog(request);
                },
                child: const Text('Review Information'),
              ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 15. APPROVAL CONFIRMATION
  // ============================================================

  Future<void> _confirmApproval(_AdminRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Approve Request?'),
          content: Text(
            'Are you sure you want to approve ${request.id} '
            'from ${request.applicantName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Approval'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        request.status = 'Approved';
        request.reviewerName = _adminName;
        request.decisionAt = DateTime.now();
        request.reviewNote = 'Request approved by $_adminName.';
        request.history.add(
          _RequestHistory(
            action: 'Approved',
            reviewer: _adminName,
            date: DateTime.now(),
            note: request.reviewNote!,
          ),
        );
      });

      _showMessage('Request ${request.id} approved successfully.');
    }
  }

  // ============================================================
  // 16. REJECTION DIALOG AND MANDATORY REASON
  // ============================================================

  Future<void> _showRejectionDialog(_AdminRequest request) async {
    _rejectionController.clear();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reject Request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request: ${request.id}'),
              const SizedBox(height: 12),
              TextField(
                controller: _rejectionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Rejection Reason *',
                  hintText: 'Enter reason for rejection...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_rejectionController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rejection reason is required.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Rejection'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final reason = _rejectionController.text.trim();

      setState(() {
        request.status = 'Rejected';
        request.reviewerName = _adminName;
        request.decisionAt = DateTime.now();
        request.rejectionReason = reason;
        request.history.add(
          _RequestHistory(
            action: 'Rejected',
            reviewer: _adminName,
            date: DateTime.now(),
            note: reason,
          ),
        );
      });

      _showMessage('Request ${request.id} rejected.');
    }
  }

  // ============================================================
  // 17. REVIEW / EDIT REQUEST INFORMATION
  // ============================================================

  Future<void> _showReviewNoteDialog(_AdminRequest request) async {
    _reviewNoteController.text = request.reviewNote ?? '';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Review Request Information'),
          content: TextField(
            controller: _reviewNoteController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Admin Review Notes',
              hintText: 'Add internal review notes...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final note = _reviewNoteController.text.trim();

                setState(() {
                  request.reviewNote = note;
                  request.history.add(
                    _RequestHistory(
                      action: 'Information Reviewed',
                      reviewer: _adminName,
                      date: DateTime.now(),
                      note: note.isEmpty
                          ? 'Request information reviewed.'
                          : note,
                    ),
                  );
                });

                Navigator.pop(dialogContext);
                _showMessage('Review notes updated.');
              },
              child: const Text('Save Review'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // 18. REQUEST HISTORY AND DECISION DETAILS
  // ============================================================

  Widget _buildHistorySection(_AdminRequest request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Request History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (request.history.isEmpty &&
            request.decisionAt == null &&
            request.reviewNote == null)
          const Text(
            'No review history available yet.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        if (request.reviewNote != null)
          _historyTile(
            'Review Note',
            request.reviewerName ?? _adminName,
            request.reviewNote!,
            request.decisionAt ?? request.submittedAt,
          ),
        if (request.decisionAt != null)
          _historyTile(
            request.status,
            request.reviewerName ?? _adminName,
            request.rejectionReason ??
                request.reviewNote ??
                'Decision recorded.',
            request.decisionAt!,
          ),
        ...request.history.map(
          (entry) => _historyTile(
            entry.action,
            entry.reviewer,
            entry.note,
            entry.date,
          ),
        ),
      ],
    );
  }

  Widget _historyTile(
    String action,
    String reviewer,
    String note,
    DateTime date,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            action,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'Reviewer: $reviewer',
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
          Text(
            'Date: ${_formatDateTime(date)}',
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(note, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // ============================================================
  // 19. LOADING, ERROR AND REFRESH STATES
  // ============================================================

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Loading requests...'),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Unable to load requests.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please try again.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() => _hasError = false);
                _refreshRequests();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshRequests() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  // ============================================================
  // 20. DATE FORMATTING AND FEEDBACK
  // ============================================================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${_formatDate(date)}  $hour:$minute $period';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

// ============================================================
// 21. REQUEST MODEL
// ============================================================

class _AdminRequest {
  final String id;
  final String applicantName;
  final String applicantId;
  final String applicantRole;
  final String type;
  final DateTime submittedAt;
  final String reason;

  final DateTime? leaveStart;
  final DateTime? leaveEnd;
  final DateTime? attendanceDate;
  final String? attachmentName;

  String status;
  String? reviewerName;
  DateTime? decisionAt;
  String? rejectionReason;
  String? reviewNote;

  final List<_RequestHistory> history = [];

  _AdminRequest({
    required this.id,
    required this.applicantName,
    required this.applicantId,
    required this.applicantRole,
    required this.type,
    required this.submittedAt,
    required this.reason,
    this.leaveStart,
    this.leaveEnd,
    this.attendanceDate,
    this.attachmentName,
    this.status = 'Pending',
    this.reviewerName,
    this.decisionAt,
    this.rejectionReason,
    this.reviewNote,
  });
}

// ============================================================
// 22. REQUEST HISTORY MODEL
// ============================================================

class _RequestHistory {
  final String action;
  final String reviewer;
  final DateTime date;
  final String note;

  _RequestHistory({
    required this.action,
    required this.reviewer,
    required this.date,
    required this.note,
  });
}
