import 'package:flutter/material.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  // MASS Theme
  static const Color _primary = Color(0xFF002366);
  static const Color _secondary = Color(0xFF0A1D56);
  static const Color _background = Color(0xFFF5F7FB);
  static const Color _divider = Color(0xFFE5E9F0);
  static const Color _success = Color(0xFF2E9D65);
  static const Color _warning = Color(0xFFE5A12B);
  static const Color _danger = Color(0xFFE05252);
  static const Color _info = Color(0xFF3985D6);

  // Demo profile information
  String _fullName = 'Mass Admin';
  String _email = 'admin@mass.edu.pk';
  String _phone = '+92 300 1234567';
  String _gender = 'Not specified';
  String _dateOfBirth = 'Not specified';
  String _address = 'Not specified';

  final String _username = 'mass_admin';
  final String _accountId = 'MASS-ADMIN-001';
  final String _createdDate = '15 December 2026';
  final String _lastLogin = '30 December 2026';

  bool _isLoading = false;
  bool _hasError = false;
  bool _profileExists = true;
  bool _hasProfilePicture = false;

  // Preferences
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _securityNotifications = true;
  bool _attendanceNotifications = true;
  bool _leaveNotifications = true;
  bool _announcementNotifications = true;
  bool _twoFactorEnabled = false;
  bool _privacyEnabled = true;

  String _selectedLanguage = 'English';

  final List<String> _languages = ['English', 'Urdu'];

  final List<String> _permissions = [
    'Student Management',
    'Teacher Management',
    'Class Management',
    'Course Management',
    'Attendance Management',
    'Reports Management',
    'Approvals Management',
  ];

  @override
  void dispose() {
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? _danger : _secondary,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _refreshProfile() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _showMessage('Profile refreshed successfully.');
  }

  void _showProfileError() {
    setState(() {
      _hasError = true;
    });
  }

  void _retryLoading() {
    setState(() {
      _hasError = false;
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = false;
      });
    });
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.refresh, color: _primary),
                title: const Text('Refresh Profile'),
                onTap: () {
                  Navigator.pop(context);
                  _refreshProfile();
                },
              ),
              ListTile(
                leading: const Icon(Icons.download_outlined, color: _primary),
                title: const Text('Download Profile'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage('Profile download will be available later.');
                },
              ),
              ListTile(
                leading: const Icon(Icons.help_outline, color: _primary),
                title: const Text('Help & Support'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage('Help & Support coming soon.');
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openEditProfile() async {
    final nameController = TextEditingController(text: _fullName);
    final emailController = TextEditingController(text: _email);
    final phoneController = TextEditingController(text: _phone);
    final addressController = TextEditingController(text: _address);

    String gender = _gender;
    String dob = _dateOfBirth;

    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: _secondary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Update your personal information.',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      const SizedBox(height: 22),

                      _formField(
                        controller: nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name.';
                          }
                          if (value.trim().length < 3) {
                            return 'Name must contain at least 3 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      _formField(
                        controller: emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email.';
                          }
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      _formField(
                        controller: phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your phone number.';
                          }
                          if (value.trim().length < 7) {
                            return 'Enter a valid phone number.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      DropdownButtonFormField<String>(
                        initialValue: gender == 'Not specified' ? null : gender,
                        decoration: _inputDecoration(
                          'Gender',
                          Icons.person_search_outlined,
                        ),
                        hint: const Text('Select Gender'),
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Female'),
                          ),
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
                          ),
                          DropdownMenuItem(
                            value: 'Not specified',
                            child: Text('Prefer not to say'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setSheetState(() {
                              gender = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 15),

                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime(1995, 1, 1),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                          );

                          if (picked != null) {
                            setSheetState(() {
                              dob =
                                  '${picked.day.toString().padLeft(2, '0')}/'
                                  '${picked.month.toString().padLeft(2, '0')}/'
                                  '${picked.year}';
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: _inputDecoration(
                            'Date of Birth',
                            Icons.calendar_month_outlined,
                          ),
                          child: Text(
                            dob == 'Not specified'
                                ? 'Select Date of Birth'
                                : dob,
                            style: TextStyle(
                              color: dob == 'Not specified'
                                  ? Colors.black45
                                  : _secondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      _formField(
                        controller: addressController,
                        label: 'Address',
                        icon: Icons.location_on_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(sheetContext, false);
                              },
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                Navigator.pop(sheetContext, true);
                              },
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: const Text('Save Changes'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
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

    if (result == true && mounted) {
      setState(() {
        _fullName = nameController.text.trim();
        _email = emailController.text.trim();
        _phone = phoneController.text.trim();
        _address = addressController.text.trim().isEmpty
            ? 'Not specified'
            : addressController.text.trim();
        _gender = gender;
        _dateOfBirth = dob;
      });

      _showMessage('Profile updated successfully.');
    }

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _primary),
      filled: true,
      fillColor: const Color(0xFFFAFBFD),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
    );
  }

  void _showPictureOptions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Profile Picture',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _secondary,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage(
                    'Gallery selection requires image picker integration.',
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage('Camera requires image picker integration.');
                },
              ),
              if (_hasProfilePicture)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: _danger),
                  title: const Text(
                    'Remove Picture',
                    style: TextStyle(color: _danger),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _hasProfilePicture = false;
                    });
                    _showMessage('Profile picture removed.');
                  },
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showChangePassword() async {
    final formKey = GlobalKey<FormState>();
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    bool showCurrent = false;
    bool showNew = false;
    bool showConfirm = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final password = newController.text;
            final hasLength = password.length >= 8;
            final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
            final hasLower = RegExp(r'[a-z]').hasMatch(password);
            final hasNumber = RegExp(r'[0-9]').hasMatch(password);
            final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=]')
                .hasMatch(password);

            final strength = [
              hasLength,
              hasUpper,
              hasLower,
              hasNumber,
              hasSpecial,
            ].where((item) => item).length;

            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'Change Password',
                style: TextStyle(
                  color: _secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: currentController,
                          obscureText: !showCurrent,
                          decoration:
                              _inputDecoration(
                                'Current Password',
                                Icons.lock_outline,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      showCurrent = !showCurrent;
                                    });
                                  },
                                  icon: Icon(
                                    showCurrent
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter your current password.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),

                        TextFormField(
                          controller: newController,
                          obscureText: !showNew,
                          onChanged: (_) {
                            setDialogState(() {});
                          },
                          decoration:
                              _inputDecoration(
                                'New Password',
                                Icons.lock_reset_outlined,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      showNew = !showNew;
                                    });
                                  },
                                  icon: Icon(
                                    showNew
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter a new password.';
                            }
                            if (value.length < 8) {
                              return 'Password must be at least 8 characters.';
                            }
                            if (value == currentController.text) {
                              return 'New password must be different.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Text(
                              'Password strength',
                              style: TextStyle(fontSize: 11),
                            ),
                            const Spacer(),
                            Text(
                              strength <= 2
                                  ? 'Weak'
                                  : strength <= 4
                                  ? 'Good'
                                  : 'Strong',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: strength <= 2
                                    ? _danger
                                    : strength <= 4
                                    ? _warning
                                    : _success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: strength / 5,
                            minHeight: 7,
                            backgroundColor: _divider,
                            color: strength <= 2
                                ? _danger
                                : strength <= 4
                                ? _warning
                                : _success,
                          ),
                        ),
                        const SizedBox(height: 8),

                        _passwordRequirement(
                          'At least 8 characters',
                          hasLength,
                        ),
                        _passwordRequirement('One uppercase letter', hasUpper),
                        _passwordRequirement('One lowercase letter', hasLower),
                        _passwordRequirement('One number', hasNumber),
                        _passwordRequirement(
                          'One special character',
                          hasSpecial,
                        ),
                        const SizedBox(height: 15),

                        TextFormField(
                          controller: confirmController,
                          obscureText: !showConfirm,
                          decoration:
                              _inputDecoration(
                                'Confirm New Password',
                                Icons.lock_outline,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      showConfirm = !showConfirm;
                                    });
                                  },
                                  icon: Icon(
                                    showConfirm
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirm your new password.';
                            }
                            if (value != newController.text) {
                              return 'Passwords do not match.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;

                    Navigator.pop(dialogContext);
                    _showMessage(
                      'Password UI validated. Actual password update '
                      'requires authentication integration.',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Password'),
                ),
              ],
            );
          },
        );
      },
    );

    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
  }

  Widget _passwordRequirement(String text, bool passed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : Icons.circle_outlined,
            color: passed ? _success : Colors.black38,
            size: 15,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: passed ? _success : Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.logout_rounded, color: _danger, size: 35),
          title: const Text(
            'Logout Confirmation',
            style: TextStyle(color: _secondary, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to logout from your admin account?',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showMessage(
                  'Logout UI confirmed. Connect Supabase Auth to '
                  'complete actual logout.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _danger,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Logout'),
            ),
          ],
        );
      },
    );
  }

  void _showSecurityInfo(String title, String description) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 17),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _primary, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _secondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    IconData? icon,
    Color? valueColor,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: Colors.black45),
            const SizedBox(width: 9),
          ],
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? _secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 5), trailing],
        ],
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            width: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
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
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: Colors.white,
                child: _hasProfilePicture
                    ? const Icon(Icons.person, color: _primary, size: 54)
                    : const Icon(
                        Icons.admin_panel_settings_rounded,
                        color: _primary,
                        size: 54,
                      ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: InkWell(
                  onTap: _showPictureOptions,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: _primary, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 17,
                      color: _primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _fullName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: const Text(
              'ADMINISTRATOR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            _email,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _statusBadge('Active', const Color(0xFF7EF0AC)),
              const SizedBox(width: 10),
              const Icon(
                Icons.calendar_today_outlined,
                color: Colors.white70,
                size: 12,
              ),
              const SizedBox(width: 5),
              const Text(
                'Member since Dec 2026',
                style: TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 19),
          OutlinedButton.icon(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return _sectionCard(
      title: 'Personal Information',
      subtitle: 'Your personal contact details',
      icon: Icons.person_outline,
      trailing: IconButton(
        tooltip: 'Edit Personal Information',
        onPressed: _openEditProfile,
        icon: const Icon(Icons.edit_outlined, color: _primary, size: 19),
      ),
      child: Column(
        children: [
          _infoRow('Full Name', _fullName, icon: Icons.person_outline),
          const Divider(height: 1, color: _divider),
          _infoRow('Email Address', _email, icon: Icons.email_outlined),
          const Divider(height: 1, color: _divider),
          _infoRow('Phone Number', _phone, icon: Icons.phone_outlined),
          const Divider(height: 1, color: _divider),
          _infoRow('Gender', _gender, icon: Icons.people_outline),
          const Divider(height: 1, color: _divider),
          _infoRow(
            'Date of Birth',
            _dateOfBirth,
            icon: Icons.calendar_month_outlined,
          ),
          const Divider(height: 1, color: _divider),
          _infoRow('Address', _address, icon: Icons.location_on_outlined),
        ],
      ),
    );
  }

  Widget _buildAccountDetails() {
    return _sectionCard(
      title: 'Role & Account Details',
      subtitle: 'Your administrative account information',
      icon: Icons.admin_panel_settings_outlined,
      child: Column(
        children: [
          _infoRow('Account Role', 'Administrator'),
          const Divider(height: 1, color: _divider),
          _infoRow('Username', _username),
          const Divider(height: 1, color: _divider),
          _infoRow('Account ID', _accountId),
          const Divider(height: 1, color: _divider),
          _infoRow('Account Status', 'Active', valueColor: _success),
          const Divider(height: 1, color: _divider),
          _infoRow('Created Date', _createdDate),
          const Divider(height: 1, color: _divider),
          _infoRow('Last Login', _lastLogin),
          const Divider(height: 1, color: _divider),
          _infoRow('Access Level', 'Full Administrative Access'),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Assigned Permissions',
              style: TextStyle(
                color: _secondary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _permissions.map((permission) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _primary.withValues(alpha: 0.12)),
                ),
                child: Text(
                  permission,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildChangePassword() {
    return _sectionCard(
      title: 'Change Password',
      subtitle: 'Keep your account password secure',
      icon: Icons.lock_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Regularly updating your password helps protect your '
            'administrative account.',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showChangePassword,
              icon: const Icon(Icons.password_outlined),
              label: const Text('Change Password'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primary,
                side: const BorderSide(color: _primary),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSecurity() {
    return _sectionCard(
      title: 'Account Security',
      subtitle: 'Security status and account protection',
      icon: Icons.shield_outlined,
      child: Column(
        children: [
          _infoRow(
            'Email Verification',
            'Verified',
            valueColor: _success,
            trailing: const Icon(Icons.verified, color: _success, size: 16),
          ),
          const Divider(height: 1, color: _divider),
          _infoRow('Phone Verification', 'Not Verified', valueColor: _warning),
          const Divider(height: 1, color: _divider),
          _infoRow(
            'Two-Factor Authentication',
            _twoFactorEnabled ? 'Enabled' : 'Disabled',
            valueColor: _twoFactorEnabled ? _success : _warning,
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Two-Factor Authentication',
              style: TextStyle(
                color: _secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              'Preview toggle. Actual security setup is not connected.',
              style: TextStyle(fontSize: 10, color: Colors.black45),
            ),
            value: _twoFactorEnabled,
            activeTrackColor: _primary,
            onChanged: (value) {
              setState(() {
                _twoFactorEnabled = value;
              });
              _showMessage(
                'Two-factor authentication preference updated locally.',
              );
            },
          ),
          const Divider(height: 1, color: _divider),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.devices_outlined, color: _primary),
            title: const Text(
              'Active Sessions',
              style: TextStyle(
                color: _secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              'View devices currently signed in',
              style: TextStyle(fontSize: 10),
            ),
            trailing: const Icon(Icons.chevron_right, size: 19),
            onTap: () {
              _showSecurityInfo(
                'Active Sessions',
                'Session management will be connected to Supabase '
                    'authentication later.',
              );
            },
          ),
          const Divider(height: 1, color: _divider),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history, color: _primary),
            title: const Text(
              'Login Activity',
              style: TextStyle(
                color: _secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              'Review recent login activity',
              style: TextStyle(fontSize: 10),
            ),
            trailing: const Icon(Icons.chevron_right, size: 19),
            onTap: () {
              _showSecurityInfo(
                'Login Activity',
                'Login history will be available after authentication '
                    'integration.',
              );
            },
          ),
          const Divider(height: 1, color: _divider),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.phonelink_erase_outlined, color: _danger),
            title: const Text(
              'Sign Out From Other Devices',
              style: TextStyle(
                color: _danger,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: _danger, size: 19),
            onTap: () {
              _showSecurityInfo(
                'Sign Out From Other Devices',
                'This action requires live session management and '
                    'is not connected in preview mode.',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _preferenceSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    IconData? icon,
  }) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      secondary: icon == null ? null : Icon(icon, color: _primary, size: 20),
      title: Text(
        title,
        style: const TextStyle(
          color: _secondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.black45, fontSize: 10),
      ),
      value: value,
      activeTrackColor: _primary,
      onChanged: onChanged,
    );
  }

  Widget _buildPreferences() {
    return _sectionCard(
      title: 'Preferences & Settings',
      subtitle: 'Customize your account preferences',
      icon: Icons.settings_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Language',
            style: TextStyle(
              color: _secondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedLanguage,
            decoration: _inputDecoration('Select Language', Icons.language),
            items: _languages.map((language) {
              return DropdownMenuItem(value: language, child: Text(language));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedLanguage = value;
                });
                _showMessage('Language preference updated locally.');
              }
            },
          ),
          const SizedBox(height: 17),
          const Text(
            'Notification Preferences',
            style: TextStyle(
              color: _secondary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          _preferenceSwitch(
            title: 'Email Notifications',
            subtitle: 'Receive updates through email',
            icon: Icons.email_outlined,
            value: _emailNotifications,
            onChanged: (value) {
              setState(() => _emailNotifications = value);
            },
          ),
          _preferenceSwitch(
            title: 'Push Notifications',
            subtitle: 'Receive app notifications',
            icon: Icons.notifications_outlined,
            value: _pushNotifications,
            onChanged: (value) {
              setState(() => _pushNotifications = value);
            },
          ),
          _preferenceSwitch(
            title: 'Security Notifications',
            subtitle: 'Important account and security alerts',
            icon: Icons.security_outlined,
            value: _securityNotifications,
            onChanged: (value) {
              setState(() => _securityNotifications = value);
            },
          ),
          _preferenceSwitch(
            title: 'Attendance Notifications',
            subtitle: 'Attendance-related updates',
            icon: Icons.fact_check_outlined,
            value: _attendanceNotifications,
            onChanged: (value) {
              setState(() => _attendanceNotifications = value);
            },
          ),
          _preferenceSwitch(
            title: 'Leave Notifications',
            subtitle: 'Student and teacher leave requests',
            icon: Icons.event_note_outlined,
            value: _leaveNotifications,
            onChanged: (value) {
              setState(() => _leaveNotifications = value);
            },
          ),
          _preferenceSwitch(
            title: 'Announcements',
            subtitle: 'School announcements and updates',
            icon: Icons.campaign_outlined,
            value: _announcementNotifications,
            onChanged: (value) {
              setState(() => _announcementNotifications = value);
            },
          ),
          const Divider(height: 22, color: _divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Account Privacy',
              style: TextStyle(
                color: _secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              'Keep personal account information private',
              style: TextStyle(fontSize: 10, color: Colors.black45),
            ),
            value: _privacyEnabled,
            activeTrackColor: _primary,
            onChanged: (value) {
              setState(() {
                _privacyEnabled = value;
              });
              _showMessage('Privacy preference updated locally.');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.logout_rounded, color: _danger),
              SizedBox(width: 10),
              Text(
                'Logout',
                style: TextStyle(
                  color: _danger,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Sign out from your administrative account on this device.',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showLogoutConfirmation,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Logout from Account'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _danger,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoNotice() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FC),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFD5E2F5)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: _primary, size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Preview Mode: Profile information and preferences use '
              'local demo data. Supabase authentication, image upload, '
              'password updates and security services will be integrated '
              'later.',
              style: TextStyle(fontSize: 11, color: _secondary, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(45),
        child: Column(
          children: [
            CircularProgressIndicator(color: _primary),
            SizedBox(height: 15),
            Text(
              'Loading admin profile...',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: _danger, size: 50),
            const SizedBox(height: 12),
            const Text(
              'Unable to load profile',
              style: TextStyle(
                color: _secondary,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retryLoading,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: _showProfileError,
              child: const Text('Show Error State'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_off_outlined,
              color: Colors.black38,
              size: 55,
            ),
            const SizedBox(height: 12),
            const Text(
              'Profile Not Found',
              style: TextStyle(
                color: _secondary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'No administrator profile information is available.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _profileExists = true;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reload Profile'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshProfile,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'More Options',
            onPressed: _showMoreOptions,
            icon: const Icon(Icons.more_vert),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingState()
            : _hasError
            ? _buildErrorState()
            : !_profileExists
            ? _buildEmptyState()
            : RefreshIndicator(
                color: _primary,
                onRefresh: _refreshProfile,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 850;

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 28 : 16,
                        vertical: 20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1050),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildProfileHeader(),
                              const SizedBox(height: 20),

                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildPersonalInformation(),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildAccountDetails()),
                                  ],
                                )
                              else ...[
                                _buildPersonalInformation(),
                                _buildAccountDetails(),
                              ],

                              _buildChangePassword(),
                              _buildAccountSecurity(),
                              _buildPreferences(),
                              _buildLogoutSection(),
                              _buildDemoNotice(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
