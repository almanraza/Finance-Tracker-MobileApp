import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  final _pages = const [
    _OBPage(
      icon: Icons.receipt_long_rounded,
      iconColor: AppColors.blue,
      title: 'Track expenses\neffortlessly',
      subtitle:
          'AI automatically categorizes every transaction. Stop guessing where your money went.',
      bg1: AppColors.blue,
      bg2: AppColors.purple,
    ),
    _OBPage(
      icon: Icons.insights_rounded,
      iconColor: AppColors.purple,
      title: 'Visualize your\nfinancial health',
      subtitle:
          'Beautiful charts show your spending patterns. Spot trends before they become problems.',
      bg1: AppColors.purple,
      bg2: AppColors.pink,
    ),
    _OBPage(
      icon: Icons.savings_rounded,
      iconColor: AppColors.green,
      title: 'Reach your\nsavings goals',
      subtitle:
          'Set budgets, track goals, and get AI-powered insights that actually help you save.',
      bg1: AppColors.green,
      bg2: AppColors.teal,
    ),
  ];

  void _next() {
    if (_page < 2) {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic);
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(children: [
          // Skip
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 20, top: 12),
              child: TextButton(
                onPressed: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: Text('Skip',
                    style: AppText.body(14, color: AppColors.t2)),
              ),
            ),
          ),

          // Pages
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              onPageChanged: (i) => setState(() => _page = i),
              itemCount: _pages.length,
              itemBuilder: (_, i) => _pages[i],
            ),
          ),

          // Dots + Button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => AnimatedContainer(
                  duration: 300.ms,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _page == i ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _page == i ? AppColors.blue : AppColors.border2,
                  ),
                )),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _next,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryBtn,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(
                      color: AppColors.blue.withOpacity(0.3),
                      blurRadius: 16, offset: const Offset(0, 4),
                    )],
                  ),
                  child: Center(child: Text(
                    _page < 2 ? 'Continue' : 'Get started',
                    style: AppText.display(15, w: FontWeight.w600,
                        color: Colors.white),
                  )),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _OBPage extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color bg1;
  final Color bg2;

  const _OBPage({required this.icon, required this.iconColor,
      required this.title, required this.subtitle,
      required this.bg1, required this.bg2});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 160, height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                colors: [bg1.withOpacity(0.15), bg2.withOpacity(0.08)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              border: Border.all(color: bg1.withOpacity(0.2)),
            ),
            child: Icon(icon, color: iconColor, size: 72),
          ).animate().scale(
              begin: const Offset(0.85, 0.85), duration: 400.ms,
              curve: Curves.easeOut),

          const SizedBox(height: 40),

          Text(title,
              textAlign: TextAlign.center,
              style: AppText.display(26, w: FontWeight.w800))
              .animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),

          const SizedBox(height: 14),

          Text(subtitle,
              textAlign: TextAlign.center,
              style: AppText.body(15))
              .animate().fadeIn(delay: 200.ms),
        ],
      ),
    );
  }
}
