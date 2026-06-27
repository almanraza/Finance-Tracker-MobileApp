import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../onboarding/onboarding_screen.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    final loggedIn = await ApiService().isLoggedIn();
    if (!mounted) return;
    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (_, a, __) =>
          loggedIn ? const DashboardScreen() : const OnboardingScreen(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Stack(
        children: [
          // Ambient glow circles
          Positioned(top: -80, left: -80,
            child: Container(width: 280, height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.blue.withOpacity(0.08), Colors.transparent]),
              )),
          ),
          Positioned(bottom: -60, right: -60,
            child: Container(width: 240, height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.purple.withOpacity(0.07), Colors.transparent]),
              )),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo icon
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    gradient: AppGradients.fab,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(
                      color: AppColors.blue.withOpacity(0.35),
                      blurRadius: 32, offset: const Offset(0, 8),
                    )],
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded,
                      color: Colors.white, size: 40),
                )
                .animate()
                .scale(begin: const Offset(0.6, 0.6), duration: 600.ms,
                    curve: Curves.elasticOut)
                .fadeIn(duration: 400.ms),

                const SizedBox(height: 20),

                Text('FinanceAI',
                    style: AppText.display(30, w: FontWeight.w800))
                    .animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),

                const SizedBox(height: 6),

                Text('Smart money, smarter life',
                    style: AppText.body(14))
                    .animate().fadeIn(delay: 450.ms),

                const SizedBox(height: 60),

                SizedBox(
                  width: 28, height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.blue.withOpacity(0.6),
                  ),
                ).animate().fadeIn(delay: 900.ms),
              ],
            ),
          ),

          // Version
          Positioned(bottom: 40, left: 0, right: 0,
            child: Text('v1.0.0',
                textAlign: TextAlign.center,
                style: AppText.label())
                .animate().fadeIn(delay: 1000.ms),
          ),
        ],
      ),
    );
  }
}
