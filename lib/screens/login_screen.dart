import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'demo_menu_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'teacher/teacher_dashboard_screen.dart';
import 'student/student_dashboard_screen.dart';

import '../features/auth/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  bool get isStudent => widget.role.toLowerCase() == 'student';

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _login() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final supabase = Supabase.instance.client;

    try {
      // STUDENT LOGIN
      if (isStudent) {
        final response = await supabase.functions.invoke(
          'student-login',
          body: {
            'student_id': _identityController.text.trim(),
            'password': _passwordController.text,
          },
        );

        if (response.data is! Map) {
          throw Exception('Invalid student login response.');
        }

        final data = Map<String, dynamic>.from(response.data as Map);

        final refreshToken = data['refresh_token'] as String?;
        final studentName = data['student_name'] as String?;
        final permanentStudentId = data['permanent_student_id'] as String?;
        final role = data['role'] as String?;

        if (refreshToken == null ||
            studentName == null ||
            permanentStudentId == null ||
            role == null ||
            role.toLowerCase() != 'student') {
          throw Exception('Invalid student login response.');
        }

        await supabase.auth.setSession(refreshToken);

        if (!mounted) return;

        context.read<AuthProvider>().login(
          userId: permanentStudentId,
          userRole: role,
          userName: studentName,
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const StudentDashboardScreen()),
          (route) => false,
        );

        return;
      }

      // ADMIN AND TEACHER LOGIN
      final authResponse = await supabase.auth.signInWithPassword(
        email: _identityController.text.trim(),
        password: _passwordController.text,
      );

      final user = authResponse.user;

      if (user == null) {
        throw Exception('Authentication failed.');
      }

      // VERIFY USER PROFILE
      final profile = await supabase
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        await supabase.auth.signOut();
        throw Exception('User profile not found.');
      }

      final actualRole = (profile['role'] as String?)?.toLowerCase();
      final expectedRole = widget.role.toLowerCase();

      if (actualRole != expectedRole) {
        await supabase.auth.signOut();

        throw Exception('This account is not authorized as ${widget.role}.');
      }

      final fullName = profile['full_name'] as String? ?? 'User';

      if (!mounted) return;

      // UPDATE AUTH PROVIDER
      context.read<AuthProvider>().login(
        userId: user.id,
        userRole: actualRole!,
        userName: fullName,
      );

      // ADMIN DASHBOARD
      if (actualRole == 'admin') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          (route) => false,
        );
      }
      // TEACHER DASHBOARD
      else if (actualRole == 'teacher') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const TeacherDashboardScreen()),
          (route) => false,
        );
      } else {
        await supabase.auth.signOut();

        if (!mounted) return;

        context.read<AuthProvider>().logout();

        throw Exception('Unsupported account role.');
      }
    } on AuthException catch (error) {
      _showMessage(error.message);
    } on PostgrestException catch (error) {
      _showMessage('Profile verification failed: ${error.message}');
    } on FunctionException catch (error) {
      _showMessage('Student login failed: ${error.details}');
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToWelcomeScreen() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DemoMenuScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final identityLabel = isStudent
        ? 'Student ID / Roll Number'
        : 'Email Address';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // BACK TO WELCOME SCREEN
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _goToWelcomeScreen,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF002366),
                          size: 28,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ROLE ICON
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          isStudent
                              ? Icons.school_rounded
                              : widget.role.toLowerCase() == 'admin'
                              ? Icons.admin_panel_settings_rounded
                              : Icons.person_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // APP NAME
                    const Text(
                      'MASS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.primary,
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

                    // LOGIN HEADING
                    SectionHeader(
                      title: '${widget.role} Login',
                      subtitle: 'Sign in to continue to your account',
                    ),

                    const SizedBox(height: 28),

                    // IDENTITY LABEL
                    Text(
                      identityLabel,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    // EMAIL OR STUDENT ID
                    TextFormField(
                      controller: _identityController,
                      keyboardType: isStudent
                          ? TextInputType.text
                          : TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: isStudent
                            ? 'Enter your Student ID'
                            : 'Enter your email address',
                        prefixIcon: Icon(
                          isStudent
                              ? Icons.badge_outlined
                              : Icons.email_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter $identityLabel';
                        }

                        if (!isStudent &&
                            !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                .hasMatch(value.trim())) {
                          return 'Please enter a valid email address';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD LABEL
                    Text(
                      'Password',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    // PASSWORD FIELD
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

                    // FORGOT PASSWORD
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

                    const SizedBox(height: 20),

                    // LOGIN BUTTON
                    PrimaryButton(
                      label: 'Login as ${widget.role}',
                      icon: Icons.login_rounded,
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),

                    const SizedBox(height: 30),

                    // FOOTER
                    const Text(
                      'SECURE ATTENDANCE SYSTEM',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'MASS Public School',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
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
}
