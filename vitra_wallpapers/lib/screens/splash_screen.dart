import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../services/app_state_service.dart';
import '../widgets/glass_components.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbController;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..forward();

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        final state = VitraStateScope.of(context);
        final destination =
            state.onboardingSeen ? const MainShell() : const OnboardingScreen();
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 520),
            pageBuilder: (_, __, ___) => destination,
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _orbController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _orbController,
            builder: (_, __) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.72 + (_orbController.value * 0.14),
                    colors: [
                      VitraTheme.accentBlue.withValues(alpha: 0.16),
                      const Color(0xFF0D1426).withValues(alpha: 0.55),
                      VitraTheme.bgDark,
                    ],
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 22),
                GlassContainer(
                  borderRadius: 99,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  color: VitraTheme.surfaceCard.withValues(alpha: 0.55),
                  child: const Text(
                    'PRO 4K • LIQUID GLASS',
                    style: TextStyle(
                      color: VitraTheme.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _orbController,
                  builder: (_, child) {
                    final scale = 0.96 + (_orbController.value * 0.06);
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.35, -0.35),
                        colors: [
                          Colors.white.withValues(alpha: 0.24),
                          VitraTheme.accentBlue.withValues(alpha: 0.14),
                          const Color(0xFF0E1424).withValues(alpha: 0.92),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: VitraTheme.accentBlue.withValues(alpha: 0.22),
                          blurRadius: 48,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GlassContainer(
                          borderRadius: 18,
                          padding: const EdgeInsets.all(14),
                          color: Colors.white.withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.lens_blur_rounded,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Vitra',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Living glass wallpapers & spatial 4K',
                          style: TextStyle(
                            color: VitraTheme.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 64),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: AnimatedBuilder(
                          animation: _progressController,
                          builder: (_, __) => LinearProgressIndicator(
                            value: _progressController.value,
                            minHeight: 3.5,
                            backgroundColor: VitraTheme.surfaceCard,
                            valueColor: const AlwaysStoppedAnimation(
                              VitraTheme.accentBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Curating 4K galleries...',
                        style: TextStyle(
                          color: VitraTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 42),
              ],
            ),
          ),
        ],
      ),
    );
  }
}