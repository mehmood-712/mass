import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'add_teacher_screen.dart';
import 'mark_attendance_screen.dart';
import 'add_student_screen.dart';
import 'admin_manage_teachers_screen.dart';
import 'admin_manage_classes_screen.dart';
import 'admin_manage_allocations_screen.dart';
import 'admin_approvals_screen.dart';
import 'mark_attendance_screen.dart';
import 'add_student_screen.dart';
import '../widgets/app_drawer.dart';
import '../data/mock_attendance_data.dart';
import '../features/auth/auth_provider.dart';
import '../features/student/student_provider.dart';
import '../features/attendance/attendance_provider.dart';
import '../features/attendance/leave_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'mark_attendance_screen.dart';
import 'attendance_records_screen.dart';
import 'manage_students_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // MASS theme colors
  static const Color _primary = Color(0xFF002366);
  static const Color _secondary = Color(0xFF0A1D56);
  static const Color _background = Color(0xFFF5F7FB);
  static const Color _divider = Color(0xFFE5E9F0);
  static const Color _present = Color(0xFF2E9D65);
  static const Color _absent = Color(0xFFE05252);
  static const Color _leave = Color(0xFFE5A12B);
  static const Color _info = Color(0xFF3985D6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () =>
                _showMessage(context, 'Notifications coming soon.'),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Admin Profile',
            onPressed: () =>
                _showMessage(context, 'Admin Profile coming soon.'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 800;
            final horizontalPadding = isWide ? 28.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 22,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeHeader(),
                      const SizedBox(height: 26),

                      _buildSectionHeader(
                        'Dashboard Overview',
                        'School statistics at a glance',
                      ),
                      const SizedBox(height: 14),

                      _buildStatisticsGrid(context, isWide: isWide),
                      const SizedBox(height: 30),

                      _buildSectionHeader(
                        'Quick Actions',
                        'Frequently used administrative tasks',
                      ),
                      const SizedBox(height: 14),

                      _buildQuickActionsGrid(context, isWide: isWide),
                      const SizedBox(height: 30),

                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildRecentActivity()),
                            const SizedBox(width: 20),
                            Expanded(child: _buildPendingRequests(context)),
                          ],
                        )
                      else ...[
                        _buildRecentActivity(),
                        const SizedBox(height: 24),
                        _buildPendingRequests(context),
                      ],

                      const SizedBox(height: 24),
                      _buildDemoNotice(),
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

  Widget _buildWelcomeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 27,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Admin!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage your school from one place.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _secondary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatisticsGrid(BuildContext context, {required bool isWide}) {
    final statistics = [
      _DashboardStat(
        title: 'Total Students',
        value: '120',
        subtitle: 'Registered students',
        icon: Icons.groups_rounded,
        color: _primary,
      ),
      _DashboardStat(
        title: 'Total Teachers',
        value: '25',
        subtitle: 'Registered teachers',
        icon: Icons.person_rounded,
        color: _info,
      ),
      _DashboardStat(
        title: 'Total Classes',
        value: '10',
        subtitle: 'Active classes',
        icon: Icons.class_rounded,
        color: _present,
      ),
      _DashboardStat(
        title: "Today's Present",
        value: '105',
        subtitle: 'Present students',
        icon: Icons.check_circle_outline,
        color: _present,
      ),
      _DashboardStat(
        title: "Today's Absent",
        value: '8',
        subtitle: 'Absent students',
        icon: Icons.cancel_outlined,
        color: _absent,
      ),
      _DashboardStat(
        title: "Today's Leave",
        value: '7',
        subtitle: 'On approved leave',
        icon: Icons.event_busy_outlined,
        color: _leave,
      ),
      _DashboardStat(
        title: 'Attendance Rate',
        value: '87.5%',
        subtitle: "Today's attendance",
        icon: Icons.analytics_outlined,
        color: _info,
      ),
      _DashboardStat(
        title: 'Pending Requests',
        value: '5',
        subtitle: 'Awaiting review',
        icon: Icons.pending_actions,
        color: _leave,
      ),
    ];

    final columns = isWide ? 4 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: statistics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isWide ? 1.65 : 1.18,
      ),
      itemBuilder: (context, index) {
        return _SummaryCard(stat: statistics[index]);
      },
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context, {required bool isWide}) {
    final actions = [
      _QuickAction(
        title: 'Add Student',
        icon: Icons.person_add_alt_1,
        color: _primary,
      ),
      _QuickAction(
        title: 'Add Teacher',
        icon: Icons.person_add_alt,
        color: _info,
      ),
      _QuickAction(
        title: 'Create Class',
        icon: Icons.class_rounded,
        color: _present,
      ),
      _QuickAction(
        title: 'Manage Allocations',
        icon: Icons.swap_horiz_rounded,
        color: _leave,
      ),
      _QuickAction(
        title: 'Mark Attendance',
        icon: Icons.fact_check_outlined,
        color: _secondary,
      ),
      _QuickAction(
        title: 'Review Requests',
        icon: Icons.rate_review_outlined,
        color: _absent,
      ),
    ];

    final columns = isWide ? 3 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isWide ? 2.8 : 2.15,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];

        return _QuickActionCard(
          action: action,

          onTap: () {
            if (action.title == 'Add Student') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddStudentScreen()),
              );
            } else if (action.title == 'Add Teacher') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTeacherScreen()),
              );
            } else if (action.title == 'Create Class') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminManageClassesScreen(),
                ),
              );
            } else if (action.title == 'Manage Allocations') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminManageAllocationsScreen(),
                ),
              );
            } else if (action.title == 'Mark Attendance') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MarkAttendanceScreen()),
              );
            } else if (action.title == 'Review Requests') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminApprovalsScreen()),
              );
            } else if (action.title == 'Create Class') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminManageClassesScreen(),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildRecentActivity() {
    final activities = [
      _ActivityItem(
        title: 'New student registered',
        subtitle: 'John Doe • Class 10',
        date: '23 Dec 2026',
        icon: Icons.person_add_alt_1,
        color: _present,
      ),
      _ActivityItem(
        title: 'New teacher added',
        subtitle: 'Jane Smith • Mathematics',
        date: '22 Dec 2026',
        icon: Icons.person_outline,
        color: _info,
      ),
      _ActivityItem(
        title: 'Attendance updated',
        subtitle: 'Class 9 • Morning session',
        date: '22 Dec 2026',
        icon: Icons.fact_check_outlined,
        color: _primary,
      ),
    ];

    return _DashboardSection(
      title: 'Recent Activity',
      subtitle: 'Latest updates from the system',
      child: Column(
        children: activities.map((activity) {
          return _ActivityTile(activity: activity);
        }).toList(),
      ),
    );
  }

  Widget _buildPendingRequests(BuildContext context) {
    final requests = [
      _PendingRequest(
        name: 'John Doe',
        requestType: 'Leave Request',
        details: 'Class 10 • 23 Dec 2026',
      ),
      _PendingRequest(
        name: 'Jane Smith',
        requestType: 'Attendance Correction',
        details: 'Class 9 • 22 Dec 2026',
      ),
    ];

    return _DashboardSection(
      title: 'Pending Requests',
      subtitle: 'Requests awaiting administrative review',
      child: Column(
        children: requests.map((request) {
          return _PendingRequestTile(
            request: request,
            onApprove: () =>
                _showMessage(context, 'Approval functionality coming soon.'),
            onReject: () =>
                _showMessage(context, 'Rejection functionality coming soon.'),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDemoNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD5E2F5)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: _primary, size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Preview Mode: Dashboard statistics and activities are '
              'sample data. Live Supabase integration will be added later.',
              style: TextStyle(fontSize: 12, color: _secondary),
            ),
          ),
        ],
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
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
}

// Dashboard statistic model

class _DashboardStat {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _DashboardStat({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

// Statistics card

class _SummaryCard extends StatelessWidget {
  final _DashboardStat stat;

  const _SummaryCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AdminDashboardScreen._divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(stat.icon, color: stat.color, size: 25),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  stat.value,
                  style: TextStyle(
                    color: stat.color,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                stat.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AdminDashboardScreen._secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                stat.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black45, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Quick action model

class _QuickAction {
  final String title;
  final IconData icon;
  final Color color;

  const _QuickAction({
    required this.title,
    required this.icon,
    required this.color,
  });
}

// Quick action card

class _QuickActionCard extends StatelessWidget {
  final _QuickAction action;
  final VoidCallback onTap;

  const _QuickActionCard({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AdminDashboardScreen._divider),
          ),
          child: Row(
            children: [
              Icon(action.icon, color: action.color, size: 23),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminDashboardScreen._secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Dashboard section container

class _DashboardSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _DashboardSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AdminDashboardScreen._divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AdminDashboardScreen._secondary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.black45, fontSize: 11),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// Recent activity model

class _ActivityItem {
  final String title;
  final String subtitle;
  final String date;
  final IconData icon;
  final Color color;

  const _ActivityItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
  });
}

// Recent activity tile

class _ActivityTile extends StatelessWidget {
  final _ActivityItem activity;

  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: activity.color.withValues(alpha: 0.10),
            child: Icon(activity.icon, color: activity.color, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    color: AdminDashboardScreen._secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  activity.subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  activity.date,
                  style: const TextStyle(color: Colors.black38, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Pending request model

class _PendingRequest {
  final String name;
  final String requestType;
  final String details;

  const _PendingRequest({
    required this.name,
    required this.requestType,
    required this.details,
  });
}

// Pending request tile

class _PendingRequestTile extends StatelessWidget {
  final _PendingRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingRequestTile({
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFD),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AdminDashboardScreen._divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request.requestType,
            style: const TextStyle(
              color: AdminDashboardScreen._secondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            request.name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            request.details,
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onReject,
                child: const Text(
                  'Reject',
                  style: TextStyle(color: AdminDashboardScreen._absent),
                ),
              ),
              const SizedBox(width: 5),
              ElevatedButton(
                onPressed: onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminDashboardScreen._primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                ),
                child: const Text('Approve'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
