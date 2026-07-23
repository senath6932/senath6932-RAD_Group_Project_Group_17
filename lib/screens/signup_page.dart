import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await AuthService().signUp(_emailController.text.trim(), _passwordController.text.trim());
      await ProfileService().getOrCreateProfile(displayName: _nameController.text.trim());
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('assets/spendly.png', height: 80),
                    const SizedBox(height: 20),
                    const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 24),
                    GlassInputField(controller: _nameController, hintText: 'Full Name', prefixIcon: Icons.person),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _emailController, hintText: 'Email', prefixIcon: Icons.email, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _passwordController, hintText: 'Password', prefixIcon: Icons.lock, obscureText: true),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _confirmController, hintText: 'Confirm Password', prefixIcon: Icons.lock_outline, obscureText: true),
                    const SizedBox(height: 24),
                    PrimaryButton(onPressed: _signUp, isLoading: _isLoading, child: const Text('SIGN UP', style: TextStyle(fontWeight: FontWeight.w600))),
                    const SizedBox(height: 16),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account? ',
                          style: const TextStyle(color: Colors.white70),
                          children: [
                            TextSpan(
                              text: 'Sign In',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                            ),
                          ],
                        ),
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
