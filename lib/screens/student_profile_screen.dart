import 'package:flutter/material.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  static const Color navyBlue = Color(0xFF002366);
  static const Color darkBlue = Color(0xFF0A1D56);
  static const Color backgroundColor = Color(0xFFF4F6FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 20),

                  _buildSection(
                    title: 'Personal Information',
                    icon: Icons.person_outline,
                    children: [
                      _buildInfoRow('Full Name', 'Hamza Yousaf'),
                      _buildInfoRow('Father Name', 'Yousaf Ali'),
                      _buildInfoRow('Date of Birth', '11 February 2018'),
                      _buildInfoRow('Gender', 'Male'),
                      _buildInfoRow(
                        'Parent Contact',
                        '0300-555-0111',
                        icon: Icons.phone_outlined,
                      ),
                      _buildInfoRow(
                        'Home Address',
                        'House 18, Model Town, Lahore',
                        icon: Icons.location_on_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildSection(
                    title: 'Admission Information',
                    icon: Icons.assignment_outlined,
                    children: [
                      _buildInfoRow('Student ID', 'MASS-01-01-2025-001'),
                      _buildInfoRow('School Code', 'MASS-01'),
                      _buildInfoRow('Admission Class', 'Class 1'),
                      _buildInfoRow('Enrollment Year', '2025'),
                      _buildInfoRow('Admission Date', '7 December 2026'),
                      _buildInfoRow('Sequence Number', '001'),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildSection(
                    title: 'Academic Information',
                    icon: Icons.school_outlined,
                    children: [
                      _buildInfoRow('Current Class', 'Class 1'),
                      _buildInfoRow('Roll Number', '001', highlight: true),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'MASS Student Profile • Read Only',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navyBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 48),
          ),

          const SizedBox(height: 14),

          const Text(
            'Hamza Yousaf',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'MASS-01-01-2025-001',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.greenAccent),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.greenAccent, size: 15),
                SizedBox(width: 6),
                Text(
                  'Active Student',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: navyBlue, size: 22),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: navyBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 4),

          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    IconData? icon,
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: Colors.blueGrey),
            const SizedBox(width: 8),
          ],

          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: highlight ? navyBlue : Colors.black87,
                fontSize: 13,
                fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
