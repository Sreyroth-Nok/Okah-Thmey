import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/services/auth_service.dart';
import 'package:okah_thmey/screens/auth/login_screen.dart';
import 'package:okah_thmey/screens/home/home_screen.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedRole = 'job_seeker';
  bool _isLoading = false;

  void _signup() async {
    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty) {
      AlertService.showWarning(context, 'Please fill in all fields');
      setState(() => _isLoading = false);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      AlertService.showError(context, 'Please enter a valid email address');
      setState(() => _isLoading = false);
      return;
    }

    if (password.length < 6) {
      AlertService.showWarning(context, 'Password must be at least 6 characters');
      setState(() => _isLoading = false);
      return;
    }

    if (phone.length < 10) {
      AlertService.showWarning(context, 'Please enter a valid phone number');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final user = await FirebaseAuthService.register(
        email: email,
        password: password,
        name: name,
        role: _selectedRole,
        phone: phone,
      );
      
      if (mounted) {
        setState(() => _isLoading = false);

        if (user != null) {
          // Sync user data to local AuthService
          await AuthService.syncFromFirebase(
            uid: user.uid,
            name: name,
            email: email,
            role: _selectedRole,
            phone: phone,
          );
          
          AlertService.showSuccess(context, 'Signup successful!');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          AlertService.showError(context, 'Signup failed');
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Create Account'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Join Okah Thmey',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppTheme.neutralDark,
                letterSpacing: -1.0,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Start your professional journey today',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.neutralGray,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              items: const [
                DropdownMenuItem(value: 'job_seeker', child: Text('Job Seeker')),
                DropdownMenuItem(value: 'employer', child: Text('Employer')),
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
              ],
              onChanged: (value) {
                setState(() => _selectedRole = value!);
              },
              decoration: const InputDecoration(
                labelText: 'I want to join as',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 40),
            _isLoading
                ? Center(child: CircularProgressIndicator(color: AppTheme.primaryBlue))
                : ElevatedButton(
                    onPressed: _signup,
                    style: ElevatedButton.styleFrom(
                      elevation: 8,
                      shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                    ),
                    child: const Text('Sign Up'),
                  ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: TextStyle(
                    color: AppTheme.neutralGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
