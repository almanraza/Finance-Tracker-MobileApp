import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../dashboard/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ApiService().login(
          email: _emailCtrl.text.trim(), password: _passCtrl.text);
      if (mounted) {
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
            (_) => false);
      }
    } catch (e) {
      setState(() { _error = e.toString();
          _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // Logo
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: AppGradients.fab,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: Colors.white, size: 24),
              ).animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),

              const SizedBox(height: 24),

              Text('Welcome back',
                  style: AppText.display(28, w: FontWeight.w800))
                  .animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 6),

              Text('Sign in to your account',
                  style: AppText.body(15))
                  .animate().fadeIn(delay: 150.ms),

              const SizedBox(height: 36),

              // Error
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.red.withOpacity(0.25)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!,
                        style: AppText.body(13, color: AppColors.red))),
                  ]),
                ).animate().shake(),

              Form(
                key: _formKey,
                child: Column(children: [
                  // Email
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: AppText.body(14, color: AppColors.t1),
                    decoration: InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(Icons.email_outlined,
                          size: 20, color: AppColors.t3),
                    ),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Enter a valid email' : null,
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 14),

                  // Password
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    style: AppText.body(14, color: AppColors.t1),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline_rounded,
                          size: 20, color: AppColors.t3),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                            size: 20, color: AppColors.t3),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Enter your password' : null,
                  ).animate().fadeIn(delay: 250.ms),

                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text('Forgot password?',
                          style: AppText.body(13,
                              w: FontWeight.w500, color: AppColors.blue)),
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  // Login button
                  GradientButton(
                    label: 'Sign in',
                    loading: _loading,
                    onTap: _login,
                  ).animate().fadeIn(delay: 350.ms),

                  const SizedBox(height: 16),

                  // Divider
                  Row(children: [
                    const Expanded(child: Divider(color: AppColors.border2)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('or', style: AppText.body(13)),
                    ),
                    const Expanded(child: Divider(color: AppColors.border2)),
                  ]).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 16),

                  // Google button
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.g_mobiledata_rounded,
                              color: Color(0xFFEA4335), size: 28),
                          const SizedBox(width: 8),
                          Text('Continue with Google',
                              style: AppText.body(14, w: FontWeight.w500,
                                  color: AppColors.t1)),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 450.ms),
                ]),
              ),

              const SizedBox(height: 32),

              // Register link
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text("Don't have an account? ",
                    style: AppText.body(14)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const RegisterScreen())),
                  child: Text('Sign up',
                      style: AppText.body(14,
                          w: FontWeight.w600, color: AppColors.blue)),
                ),
              ]).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
