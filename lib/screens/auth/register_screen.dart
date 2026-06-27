import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../dashboard/dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ApiService().register(
          email: _emailCtrl.text.trim(),
          fullName: _nameCtrl.text.trim(),
          password: _passCtrl.text);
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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 8),
            Text('Create account',
                style: AppText.display(28, w: FontWeight.w800))
                .animate().fadeIn(),
            const SizedBox(height: 6),
            Text('Start your financial journey today',
                style: AppText.body(15))
                .animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 36),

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
                child: Text(_error!,
                    style: AppText.body(13, color: AppColors.red)),
              ),

            Form(
              key: _formKey,
              child: Column(children: [
                TextFormField(
                  controller: _nameCtrl,
                  style: AppText.body(14, color: AppColors.t1),
                  decoration: InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded,
                        size: 20, color: AppColors.t3),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter your name' : null,
                ).animate().fadeIn(delay: 150.ms),

                const SizedBox(height: 14),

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

                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  style: AppText.body(14, color: AppColors.t1),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    helperText: 'Min 8 characters, 1 uppercase, 1 number',
                    helperStyle: AppText.label(),
                    prefixIcon: Icon(Icons.lock_outline_rounded,
                        size: 20, color: AppColors.t3),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                          size: 20, color: AppColors.t3),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.length < 8) return 'Min 8 characters';
                    if (!v.contains(RegExp(r'[A-Z]'))) return 'Add an uppercase letter';
                    if (!v.contains(RegExp(r'\d'))) return 'Add a number';
                    return null;
                  },
                ).animate().fadeIn(delay: 250.ms),

                const SizedBox(height: 24),

                GradientButton(
                  label: 'Create account',
                  loading: _loading,
                  onTap: _register,
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 16),

                Text(
                  'By creating an account you agree to our Terms of Service and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: AppText.label(),
                ).animate().fadeIn(delay: 350.ms),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
