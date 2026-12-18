import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'teacher_dashboard_screen.dart';
import 'student_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'Teacher';
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final supabase = Supabase.instance.client;

    try {
      // STUDENT LOGIN
      if (_selectedRole == 'Student') {
        final response = await supabase.functions.invoke(
          'student-login',
          body: {
            'student_id': _identityController.text.trim(),
            'password': _passwordController.text,
          },
        );

        final data = Map<String, dynamic>.from(response.data as Map);

        final accessToken = data['access_token'] as String?;
        final refreshToken = data['refresh_token'] as String?;
        final studentName = data['student_name'] as String?;
        final permanentStudentId = data['permanent_student_id'] as String?;
        final role = data['role'] as String?;

        if (accessToken == null ||
            refreshToken == null ||
            studentName == null ||
            permanentStudentId == null ||
            role != 'student') {
          throw Exception('Student login response is incomplete.');
        }

        // Establish the Supabase Auth session.
        await supabase.auth.setSession(refreshToken);

        if (!mounted) return;

        // Save student identity in the existing AuthProvider.
        context.read<AuthProvider>().login(
          userId: permanentStudentId,
          userRole: role!,
          userName: studentName,
        );

        // Open Student Dashboard.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const StudentDashboardScreen()),
          (route) => false,
        );

        return;
      }

      // TEACHER LOGIN - EXISTING IMPLEMENTATION
      final authResponse = await supabase.auth.signInWithPassword(
        email: _identityController.text.trim(),
        password: _passwordController.text,
      );

      final user = authResponse.user;

      if (user == null) {
        throw Exception('Authentication failed. Please try again.');
      }

      final profile = await supabase
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        await supabase.auth.signOut();
        throw Exception('Teacher profile not found.');
      }

      final role = (profile['role'] as String?)?.toLowerCase();

      if (role != 'teacher') {
        await supabase.auth.signOut();
        throw Exception('This account is not authorized as a teacher.');
      }

      final fullName = profile['full_name'] as String;

      debugPrint('LOGIN USER ID: ${user.id}');
      debugPrint('LOGIN PROFILE NAME: $fullName');
      debugPrint('LOGIN PROFILE ROLE: $role');

      if (!mounted) return;

      context.read<AuthProvider>().login(
        userId: user.id,
        userRole: role!,
        userName: fullName,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TeacherDashboardScreen()),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (mounted) {
        _showMessage(error.message);
      }
    } on PostgrestException catch (error) {
      if (mounted) {
        _showMessage('Profile verification failed: ${error.message}');
      }
    } on FunctionException catch (error) {
      if (mounted) {
        _showMessage('Student login failed: ${error.details}');
      }
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = _selectedRole == 'Teacher';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF002366),
                          size: 28,
                        ),
                        tooltip: 'Back to Welcome Screen',
                      ),
                    ),

                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: const Color(0xFF002366),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'MASS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF002366),
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Student Attendance Management System',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppTheme.textSecondary),
                    ),

                    const SizedBox(height: 36),

                    const SectionHeader(
                      title: 'Welcome Back',
                      subtitle: 'Sign in to continue to your account',
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Login as',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildRoleButton(
                              role: 'Teacher',
                              icon: Icons.person_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildRoleButton(
                              role: 'Student',
                              icon: Icons.school_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      isTeacher ? 'Email Address' : 'Student ID / Roll Number',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _identityController,
                      keyboardType: isTeacher
                          ? TextInputType.emailAddress
                          : TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: isTeacher
                            ? 'Enter your email address'
                            : 'Enter your Student ID or roll number',
                        prefixIcon: Icon(
                          isTeacher
                              ? Icons.email_outlined
                              : Icons.badge_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return isTeacher
                              ? 'Please enter your email address'
                              : 'Please enter your Student ID or roll number';
                        }

                        if (isTeacher &&
                            !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                .hasMatch(value.trim())) {
                          return 'Please enter a valid email address';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Password',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }

                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          _showMessage(
                            'Please contact your school administrator '
                            'for password assistance.',
                          );
                        },
                        child: const Text('Forgot Password?'),
                      ),
                    ),

                    const SizedBox(height: 18),

                    PrimaryButton(
                      label: 'Login',
                      icon: Icons.login_rounded,
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'SECURE ATTENDANCE SYSTEM',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppTheme.textSecondary,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'MASS Public School',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleButton({required String role, required IconData icon}) {
    final isSelected = _selectedRole == role;

    return Material(
      color: isSelected ? const Color(0xFF002366) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() {
            _selectedRole = role;
            _identityController.clear();
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                role,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
