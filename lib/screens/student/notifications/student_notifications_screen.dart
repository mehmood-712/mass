import 'package:flutter/material.dart';

enum NotificationCategory {
  attendance,
  leave,
  academic,
  timetable,
  announcements,
  general,
}

enum NotificationReadFilter { all, unread, read, important }

enum NotificationSort { newest, oldest }

enum NotificationAction { details, markRead, markUnread, important, delete }

class StudentNotification {
  StudentNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.dateTime,
    required this.sender,
    required this.priority,
    required this.relatedInformation,
    required this.actionLabel,
    this.isRead = false,
    this.isImportant = false,
  });

  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final DateTime dateTime;
  final String sender;
  final String priority;
  final String relatedInformation;
  final String actionLabel;

  bool isRead;
  bool isImportant;
}

class StudentNotificationsScreen extends StatefulWidget {
  const StudentNotificationsScreen({super.key});

  @override
  State<StudentNotificationsScreen> createState() =>
      _StudentNotificationsScreenState();
}

class _StudentNotificationsScreenState
    extends State<StudentNotificationsScreen> {
  final TextEditingController _searchController = TextEditingController();

  late List<StudentNotification> _notifications;

  NotificationCategory? _selectedCategory;
  NotificationReadFilter _readFilter = NotificationReadFilter.all;
  NotificationSort _sort = NotificationSort.newest;

  final Set<String> _selectedIds = {};

  bool _isLoading = false;
  bool _hasError = false;
  bool _selectionMode = false;
  bool _showSearch = false;

  final Map<NotificationCategory, bool> _categorySettings = {
    NotificationCategory.attendance: true,
    NotificationCategory.leave: true,
    NotificationCategory.academic: true,
    NotificationCategory.timetable: true,
    NotificationCategory.announcements: true,
    NotificationCategory.general: true,
  };

  bool _pushNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _notifications = _getDemoNotifications();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StudentNotification> _getDemoNotifications() {
    final now = DateTime.now();

    return [
      StudentNotification(
        id: '1',
        title: 'Attendance Update',
        message: 'Your attendance for today has been marked Present. Keep maintaining your attendance record.',
        category: NotificationCategory.attendance,
        dateTime: now.subtract(const Duration(hours: 2)),
        sender: 'Class Teacher',
        priority: 'Normal',
        relatedInformation: 'Attendance Status: Present',
        actionLabel: 'View My Attendance',
        isImportant: false,
      ),
      StudentNotification(
        id: '2',
        title: 'Examination Result Published',
        message: 'Your First Term examination result has been published. You can now view your subject-wise marks and overall performance.',
        category: NotificationCategory.academic,
        dateTime: now.subtract(const Duration(hours: 3)),
        sender: 'School Administration',
        priority: 'High',
        relatedInformation: 'Examination: First Term',
        actionLabel: 'View Academic Performance',
        isImportant: true,
      ),
      StudentNotification(
        id: '3',
        title: 'Timetable Updated',
        message: 'Your class timetable has been updated. Please check the latest subject and period schedule.',
        category: NotificationCategory.timetable,
        dateTime: now.subtract(const Duration(hours: 5)),
        sender: 'School Administration',
        priority: 'Normal',
        relatedInformation: 'Academic Year: 2026–2027',
        actionLabel: 'View Timetable',
      ),
      StudentNotification(
        id: '4',
        title: 'Leave Request Approved',
        message: 'Your leave request for 28 December has been approved by the school administration.',
        category: NotificationCategory.leave,
        dateTime: now.subtract(const Duration(days: 1, hours: 2)),
        sender: 'School Administration',
        priority: 'Normal',
        relatedInformation: 'Leave Date: 28 December',
        actionLabel: 'View Leave Request',
        isRead: true,
      ),
      StudentNotification(
        id: '5',
        title: 'School Announcement',
        message: 'Students are advised to bring their required books and notebooks according to the updated class timetable.',
        category: NotificationCategory.announcements,
        dateTime: now.subtract(const Duration(days: 1, hours: 5)),
        sender: 'School Administration',
        priority: 'High',
        relatedInformation: 'Notice Type: General Announcement',
        actionLabel: 'View Announcement',
        isImportant: true,
      ),
      StudentNotification(
        id: '6',
        title: 'Attendance Reminder',
        message: 'Your attendance record requires attention. Please ensure regular attendance in all classes.',
        category: NotificationCategory.attendance,
        dateTime: now.subtract(const Duration(days: 2)),
        sender: 'Class Teacher',
        priority: 'Normal',
        relatedInformation: 'Reminder: Regular Attendance',
        actionLabel: 'View My Attendance',
        isRead: true,
      ),
      StudentNotification(
        id: '7',
        title: 'Leave Request Received',
        message: 'Your leave request has been successfully received and is waiting for approval.',
        category: NotificationCategory.leave,
        dateTime: now.subtract(const Duration(days: 3)),
        sender: 'School Administration',
        priority: 'Normal',
        relatedInformation: 'Request Status: Pending',
        actionLabel: 'View Leave Request',
      ),
      StudentNotification(
        id: '8',
        title: 'Welcome to MASS',
        message: 'Welcome to the MASS Student Portal. You can use this application to check your attendance, timetable, subjects and academic performance.',
        category: NotificationCategory.general,
        dateTime: now.subtract(const Duration(days: 8)),
        sender: 'MASS Administration',
        priority: 'Normal',
        relatedInformation: 'MASS Student Portal',
        actionLabel: 'Got It',
        isRead: true,
      ),
    ];
  }

  int get _totalCount => _notifications.length;

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  int get _importantCount =>
      _notifications.where((notification) => notification.isImportant).length;

  List<StudentNotification> get _filteredNotifications {
    List<StudentNotification> result = List.from(_notifications);

    if (_selectedCategory != null) {
      result = result
          .where((item) => item.category == _selectedCategory)
          .toList();
    }

    switch (_readFilter) {
      case NotificationReadFilter.unread:
        result = result.where((item) => !item.isRead).toList();
        break;
      case NotificationReadFilter.read:
        result = result.where((item) => item.isRead).toList();
        break;
      case NotificationReadFilter.important:
        result = result.where((item) => item.isImportant).toList();
        break;
      case NotificationReadFilter.all:
        break;
    }

    final query = _searchController.text.trim().toLowerCase();

    if (query.isNotEmpty) {
      result = result.where((item) {
        return item.title.toLowerCase().contains(query) ||
            item.message.toLowerCase().contains(query) ||
            item.sender.toLowerCase().contains(query) ||
            _categoryName(item.category).toLowerCase().contains(query);
      }).toList();
    }

    result.sort((a, b) {
      if (_sort == NotificationSort.newest) {
        return b.dateTime.compareTo(a.dateTime);
      }
      return a.dateTime.compareTo(b.dateTime);
    });

    return result;
  }

  int _unreadCategoryCount(NotificationCategory category) {
    return _notifications
        .where((item) => item.category == category && !item.isRead)
        .length;
  }

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
      _selectedIds.clear();
      _selectionMode = false;
    });

    _showMessage('All notifications marked as read.');
  }

  void _markSelectedAsRead() {
    setState(() {
      for (final notification in _notifications) {
        if (_selectedIds.contains(notification.id)) {
          notification.isRead = true;
        }
      }

      _selectedIds.clear();
      _selectionMode = false;
    });

    _showMessage('Selected notifications marked as read.');
  }

  Future<void> _deleteNotification(StudentNotification notification) async {
    final confirmed = await _showDeleteConfirmation(
      title: 'Delete Notification?',
      message: 'Are you sure you want to delete this notification?',
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _notifications.removeWhere((item) => item.id == notification.id);
      _selectedIds.remove(notification.id);
    });

    _showMessage('Notification deleted.');
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;

    final confirmed = await _showDeleteConfirmation(
      title: 'Delete Selected Notifications?',
      message:
          'Are you sure you want to delete ${_selectedIds.length} selected notifications?',
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _notifications.removeWhere((item) => _selectedIds.contains(item.id));
      _selectedIds.clear();
      _selectionMode = false;
    });

    _showMessage('Selected notifications deleted.');
  }

  Future<bool> _showDeleteConfirmation({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _refreshNotifications() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _showMessage('Notifications refreshed.');
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _toggleSelection(StudentNotification notification) {
    setState(() {
      if (_selectedIds.contains(notification.id)) {
        _selectedIds.remove(notification.id);
      } else {
        _selectedIds.add(notification.id);
      }

      if (_selectedIds.isEmpty) {
        _selectionMode = false;
      }
    });
  }

  void _startSelection(StudentNotification notification) {
    setState(() {
      _selectionMode = true;
      _selectedIds.add(notification.id);
    });
  }

  void _selectAllVisible() {
    setState(() {
      for (final item in _filteredNotifications) {
        _selectedIds.add(item.id);
      }
      _selectionMode = true;
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _readFilter = NotificationReadFilter.all;
      _sort = NotificationSort.newest;
      _searchController.clear();
    });
  }

  void _handleNotificationAction(
    NotificationAction action,
    StudentNotification notification,
  ) {
    switch (action) {
      case NotificationAction.details:
        _openNotificationDetails(notification);
        break;

      case NotificationAction.markRead:
        setState(() => notification.isRead = true);
        _showMessage('Marked as read.');
        break;

      case NotificationAction.markUnread:
        setState(() => notification.isRead = false);
        _showMessage('Marked as unread.');
        break;

      case NotificationAction.important:
        setState(() {
          notification.isImportant = !notification.isImportant;
        });
        _showMessage(
          notification.isImportant
              ? 'Added to important notifications.'
              : 'Removed from important notifications.',
        );
        break;

      case NotificationAction.delete:
        _deleteNotification(notification);
        break;
    }
  }

  void _openNotificationDetails(StudentNotification notification) {
    setState(() {
      notification.isRead = true;
    });

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _categoryIcon(notification.category, size: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _categoryName(notification.category),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (notification.isImportant)
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.orange,
                          size: 27,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    notification.message,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                  const SizedBox(height: 22),
                  _detailRow(
                    Icons.calendar_today_outlined,
                    'Date & Time',
                    _formatDateTime(notification.dateTime),
                  ),
                  _detailRow(
                    Icons.person_outline,
                    'Sender',
                    notification.sender,
                  ),
                  _detailRow(
                    Icons.flag_outlined,
                    'Priority',
                    notification.priority,
                  ),
                  _detailRow(
                    Icons.info_outline,
                    'Related Information',
                    notification.relatedInformation,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _handleRelatedAction(notification);
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: Text(notification.actionLabel),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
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

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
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

  void _handleRelatedAction(StudentNotification notification) {
    // Destination screens will be connected during navigation integration.
    _showMessage(
      '${notification.actionLabel} will be connected in the integration phase.',
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Widget settingSwitch({
              required String title,
              required String subtitle,
              required bool value,
              required ValueChanged<bool> onChanged,
              IconData? icon,
            }) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: icon == null ? null : Icon(icon),
                title: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
                value: value,
                onChanged: onChanged,
              );
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Notification Settings',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose which updates you want to receive.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Notification Categories',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ..._categorySettings.keys.map((category) {
                        return settingSwitch(
                          title: _categoryName(category),
                          subtitle:
                              'Receive ${_categoryName(category).toLowerCase()} updates',
                          value: _categorySettings[category]!,
                          icon: _categoryIconData(category),
                          onChanged: (value) {
                            setState(() {
                              _categorySettings[category] = value;
                            });
                            setSheetState(() {});
                          },
                        );
                      }),
                      const Divider(height: 25),
                      const Text(
                        'General Preferences',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      settingSwitch(
                        title: 'Push Notifications',
                        subtitle: 'Allow notifications on your device',
                        value: _pushNotifications,
                        icon: Icons.notifications_active_outlined,
                        onChanged: (value) {
                          setState(() => _pushNotifications = value);
                          setSheetState(() {});
                        },
                      ),
                      settingSwitch(
                        title: 'Sound',
                        subtitle: 'Play a sound for new notifications',
                        value: _soundEnabled,
                        icon: Icons.volume_up_outlined,
                        onChanged: (value) {
                          setState(() => _soundEnabled = value);
                          setSheetState(() {});
                        },
                      ),
                      settingSwitch(
                        title: 'Vibration',
                        subtitle: 'Vibrate when a notification arrives',
                        value: _vibrationEnabled,
                        icon: Icons.vibration,
                        onChanged: (value) {
                          setState(() => _vibrationEnabled = value);
                          setSheetState(() {});
                        },
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Done'),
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

  void _openFilterSettings() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter & Sort',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Notification Status',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _filterChoice(
                          'All',
                          NotificationReadFilter.all,
                          setSheetState,
                        ),
                        _filterChoice(
                          'Unread',
                          NotificationReadFilter.unread,
                          setSheetState,
                        ),
                        _filterChoice(
                          'Read',
                          NotificationReadFilter.read,
                          setSheetState,
                        ),
                        _filterChoice(
                          'Important',
                          NotificationReadFilter.important,
                          setSheetState,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Sort By',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    RadioGroup<NotificationSort>(
                      groupValue: _sort,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _sort = value);
                        setSheetState(() {});
                      },
                      child: Column(
                        children: const [
                          RadioListTile<NotificationSort>(
                            value: NotificationSort.newest,
                            title: Text('Newest First'),
                            dense: true,
                          ),
                          RadioListTile<NotificationSort>(
                            value: NotificationSort.oldest,
                            title: Text('Oldest First'),
                            dense: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _readFilter = NotificationReadFilter.all;
                              _sort = NotificationSort.newest;
                            });
                            setSheetState(() {});
                          },
                          child: const Text('Reset'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Apply Filters'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _filterChoice(
    String label,
    NotificationReadFilter value,
    StateSetter setSheetState,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: _readFilter == value,
      onSelected: (_) {
        setState(() => _readFilter = value);
        setSheetState(() {});
      },
    );
  }

  String _categoryName(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.attendance:
        return 'Attendance';
      case NotificationCategory.leave:
        return 'Leave';
      case NotificationCategory.academic:
        return 'Academic';
      case NotificationCategory.timetable:
        return 'Timetable';
      case NotificationCategory.announcements:
        return 'Announcements';
      case NotificationCategory.general:
        return 'General';
    }
  }

  IconData _categoryIconData(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.attendance:
        return Icons.calendar_month_outlined;
      case NotificationCategory.leave:
        return Icons.event_available_outlined;
      case NotificationCategory.academic:
        return Icons.school_outlined;
      case NotificationCategory.timetable:
        return Icons.schedule_outlined;
      case NotificationCategory.announcements:
        return Icons.campaign_outlined;
      case NotificationCategory.general:
        return Icons.notifications_none_outlined;
    }
  }

  Color _categoryColor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.attendance:
        return Colors.blue;
      case NotificationCategory.leave:
        return Colors.green;
      case NotificationCategory.academic:
        return Colors.deepPurple;
      case NotificationCategory.timetable:
        return Colors.orange;
      case NotificationCategory.announcements:
        return Colors.pink;
      case NotificationCategory.general:
        return Colors.teal;
    }
  }

  Widget _categoryIcon(NotificationCategory category, {double size = 42}) {
    final color = _categoryColor(category);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(_categoryIconData(category), color: color, size: size * 0.52),
    );
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${_formatDate(date)} · $hour:$minute $period';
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

  String _dateGroupTitle(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return 'Today';
    if (target == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }

    if (target.isAfter(today.subtract(const Duration(days: 7)))) {
      return 'This Week';
    }

    return 'Earlier';
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            title: 'Total',
            count: _totalCount,
            icon: Icons.notifications_none_rounded,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            title: 'Unread',
            count: _unreadCount,
            icon: Icons.mark_email_unread_outlined,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            title: 'Important',
            count: _importantCount,
            icon: Icons.star_outline_rounded,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 9),
          Text(
            count.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final categories = <NotificationCategory?>[
      null,
      NotificationCategory.attendance,
      NotificationCategory.leave,
      NotificationCategory.academic,
      NotificationCategory.timetable,
      NotificationCategory.announcements,
      NotificationCategory.general,
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _selectedCategory == category;

          final label = category == null ? 'All' : _categoryName(category);

          final count = category == null
              ? _unreadCount
              : _unreadCategoryCount(category);

          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (count > 0) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.2)
                          : Theme.of(context).colorScheme.primary
                                .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            onSelected: (_) {
              setState(() => _selectedCategory = category);
            },
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search notifications...',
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
              isDense: true,
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(13),
          ),
          child: IconButton(
            tooltip: 'Filter and Sort',
            onPressed: _openFilterSettings,
            icon: Icon(
              Icons.tune_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveFilterInfo() {
    final hasFilters =
        _selectedCategory != null ||
        _readFilter != NotificationReadFilter.all ||
        _sort != NotificationSort.newest ||
        _searchController.text.isNotEmpty;

    if (!hasFilters) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${_filteredNotifications.length} notification(s) found',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _clearFilters,
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantSection(List<StudentNotification> items) {
    final showSeparateSection =
        _selectedCategory == null &&
        _readFilter == NotificationReadFilter.all &&
        _searchController.text.isEmpty;

    if (!showSeparateSection) return const SizedBox.shrink();

    final importantItems = items
        .where((item) => item.isImportant)
        .take(3)
        .toList();

    if (importantItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.orange, size: 20),
            const SizedBox(width: 7),
            const Text(
              'Important Notifications',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              '${importantItems.length}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...importantItems.map(
          (item) => _buildNotificationCard(item, highlighted: true),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildNotificationList() {
    if (_hasError) {
      return _buildErrorState();
    }

    if (_isLoading && _notifications.isEmpty) {
      return _buildLoadingState();
    }

    final items = _filteredNotifications;

    if (items.isEmpty) {
      return _buildEmptyState();
    }

    final showImportantSeparately =
        _selectedCategory == null &&
        _readFilter == NotificationReadFilter.all &&
        _searchController.text.isEmpty;

    final listItems = showImportantSeparately
        ? items.where((item) => !item.isImportant).toList()
        : items;

    final groupedItems = <String, List<StudentNotification>>{};

    for (final item in listItems) {
      final group = _dateGroupTitle(item.dateTime);
      groupedItems.putIfAbsent(group, () => []).add(item);
    }

    const groupOrder = ['Today', 'Yesterday', 'This Week', 'Earlier'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImportantSection(items),
        if (listItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No other notifications.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ...groupOrder.where(groupedItems.containsKey).map((group) {
          final groupNotifications = groupedItems[group]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                child: Row(
                  children: [
                    Text(
                      group,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
              ),
              ...groupNotifications.map((item) => _buildNotificationCard(item)),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildNotificationCard(
    StudentNotification notification, {
    bool highlighted = false,
  }) {
    final isSelected = _selectedIds.contains(notification.id);
    final color = _categoryColor(notification.category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(notification.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          return _showDeleteConfirmation(
            title: 'Delete Notification?',
            message: 'This notification will be permanently removed.',
          );
        },
        onDismissed: (_) {
          setState(() {
            _notifications.removeWhere((item) => item.id == notification.id);
            _selectedIds.remove(notification.id);
          });
          _showMessage('Notification deleted.');
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.delete_outline,
            color: Colors.white,
            size: 27,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () {
              if (_selectionMode) {
                _toggleSelection(notification);
              } else {
                _openNotificationDetails(notification);
              }
            },
            onLongPress: () => _startSelection(notification),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.08)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : highlighted
                      ? Colors.orange.withOpacity(0.45)
                      : Colors.grey.withOpacity(0.15),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_selectionMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 9, top: 7),
                      child: Icon(
                        isSelected ? Icons.check_circle : Icons.circle_outlined,
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(right: 11, top: 2),
                      child: _categoryIcon(notification.category),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                style: TextStyle(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w600
                                      : FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (notification.isImportant)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.star_rounded,
                                  color: Colors.orange,
                                  size: 19,
                                ),
                              ),
                            if (!_selectionMode)
                              PopupMenuButton<NotificationAction>(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 190,
                                ),
                                icon: Icon(
                                  Icons.more_vert,
                                  size: 20,
                                  color: Colors.grey.shade600,
                                ),
                                onSelected: (action) {
                                  _handleNotificationAction(
                                    action,
                                    notification,
                                  );
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: NotificationAction.details,
                                    child: _MenuItem(
                                      icon: Icons.open_in_new,
                                      title: 'View Details',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: notification.isRead
                                        ? NotificationAction.markUnread
                                        : NotificationAction.markRead,
                                    child: _MenuItem(
                                      icon: notification.isRead
                                          ? Icons.mark_email_unread_outlined
                                          : Icons.mark_email_read_outlined,
                                      title: notification.isRead
                                          ? 'Mark as Unread'
                                          : 'Mark as Read',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: NotificationAction.important,
                                    child: _MenuItem(
                                      icon: notification.isImportant
                                          ? Icons.star_outline
                                          : Icons.star,
                                      title: notification.isImportant
                                          ? 'Remove Important'
                                          : 'Mark Important',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: NotificationAction.delete,
                                    child: _MenuItem(
                                      icon: Icons.delete_outline,
                                      title: 'Delete',
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 7,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _smallLabel(
                              _categoryName(notification.category),
                              color,
                            ),
                            _smallLabel(
                              notification.isRead ? 'Read' : 'Unread',
                              notification.isRead ? Colors.grey : Colors.blue,
                            ),
                            if (notification.isImportant)
                              _smallLabel('Important', Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                _formatDateTime(notification.dateTime),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            if (!notification.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _smallLabel(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = _searchController.text.trim().isNotEmpty;

    String title;
    String subtitle;
    IconData icon;

    if (hasSearch) {
      title = 'No Search Results';
      subtitle = 'Try another keyword or clear your search.';
      icon = Icons.search_off_rounded;
    } else if (_readFilter == NotificationReadFilter.unread) {
      title = 'No Unread Notifications';
      subtitle = 'You are all caught up. There are no unread updates.';
      icon = Icons.mark_email_read_outlined;
    } else if (_notifications.isEmpty) {
      title = 'No Notifications Yet';
      subtitle = 'New school updates will appear here.';
      icon = Icons.notifications_none_rounded;
    } else {
      title = 'No Notifications Found';
      subtitle = 'Try changing your category or filter settings.';
      icon = Icons.inbox_outlined;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65, horizontal: 25),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 65, color: Colors.grey.shade400),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            if (hasSearch || _selectedCategory != null) ...[
              const SizedBox(height: 14),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(
        4,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 112,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.12),
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to Load Notifications',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(
              'Please check your connection and try again.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 15),
            FilledButton.icon(
              onPressed: _refreshNotifications,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionBar() {
    if (!_selectionMode) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            '${_selectedIds.length} selected',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          TextButton(
            onPressed: _selectAllVisible,
            child: const Text('Select All'),
          ),
          IconButton(
            tooltip: 'Mark selected as read',
            onPressed: _markSelectedAsRead,
            icon: const Icon(Icons.mark_email_read_outlined),
          ),
          IconButton(
            tooltip: 'Delete selected',
            onPressed: _deleteSelected,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
          IconButton(
            tooltip: 'Cancel selection',
            onPressed: () {
              setState(() {
                _selectionMode = false;
                _selectedIds.clear();
              });
            },
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: _selectionMode
            ? Text('${_selectedIds.length} Selected')
            : const Text(
                'Notifications',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
        actions: [
          if (_selectionMode)
            IconButton(
              tooltip: 'Select All',
              onPressed: _selectAllVisible,
              icon: const Icon(Icons.select_all),
            )
          else ...[
            IconButton(
              tooltip: 'Search',
              onPressed: () {
                setState(() => _showSearch = !_showSearch);
                if (!_showSearch) {
                  _searchController.clear();
                }
              },
              icon: Icon(_showSearch ? Icons.close : Icons.search),
            ),
            IconButton(
              tooltip: 'Mark All as Read',
              onPressed: _unreadCount == 0 ? null : _markAllAsRead,
              icon: const Icon(Icons.done_all),
            ),
            IconButton(
              tooltip: 'Notification Settings',
              onPressed: _openSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _isLoading ? null : _refreshNotifications,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshNotifications,
        color: primaryColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            if (_hasError) ...[
              _buildErrorState(),
            ] else ...[
              _buildSummaryCards(),
              const SizedBox(height: 22),
              if (_showSearch) ...[
                _buildSearchAndFilter(),
                const SizedBox(height: 15),
              ],
              const Text(
                'Categories',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildCategoryFilters(),
              const SizedBox(height: 17),
              if (!_showSearch) _buildSearchAndFilter(),
              _buildActiveFilterInfo(),
              const SizedBox(height: 13),
              _buildSelectionBar(),
              if (_isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
              ],
              _buildNotificationList(),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.title, this.color});

  final IconData icon;
  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color ?? Theme.of(context).iconTheme.color),
        const SizedBox(width: 12),
        Text(title, style: TextStyle(color: color)),
      ],
    );
  }
}
