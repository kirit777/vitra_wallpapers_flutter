import 'dart:math' as math;
import 'dart:ui';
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
  late final AnimationController _orbitController;
  late final AnimationController _progressController;
  late final AnimationController _revealController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        final state = VitraStateScope.of(context);
        final destination =
            state.onboardingSeen ? const MainShell() : const OnboardingScreen();
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => destination,
            transitionsBuilder: (_, anim, __, child) => FadeTransition(
              opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              child: child,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _progressController.dispose();
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fadeIn = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutCubic,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF04060C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Deep atmospheric light caustics
          AnimatedBuilder(
            animation: _orbitController,
            builder: (_, __) {
              final angle = _orbitController.value * 2 * math.pi;
              return CustomPaint(
                painter: _SplashAtmospherePainter(angle: angle),
              );
            },
          ),

          SafeArea(
            child: FadeTransition(
              opacity: fadeIn,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  GlassContainer(
                    borderRadius: 99,
                    blur: 18,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    color: Colors.white.withValues(alpha: 0.05),
                    borderColor: Colors.white.withValues(alpha: 0.14),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 11,
                          color: VitraTheme.accentBlue,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'PRO 4K • LIQUID GLASS',
                          style: TextStyle(
                            color: VitraTheme.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Photorealistic Refractive Glass Orb
                  AnimatedBuilder(
                    animation: _orbitController,
                    builder: (_, child) {
                      final angle = _orbitController.value * 2 * math.pi;
                      final floatY = math.sin(angle * 2) * 5;
                      return Transform.translate(
                        offset: Offset(0, floatY),
                        child: SizedBox(
                          width: 268,
                          height: 268,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(268, 268),
                                painter: _RefractiveOrbPainter(angle: angle),
                              ),
                              ClipOval(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                  child: Container(
                                    width: 228,
                                    height: 228,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        center: const Alignment(-0.32, -0.4),
                                        radius: 0.92,
                                        colors: [
                                          Colors.white.withValues(alpha: 0.16),
                                          const Color(0xFF1A2540).withValues(alpha: 0.35),
                                          const Color(0xFF070B14).withValues(alpha: 0.85),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        width: 1.1,
                                      ),
                                    ),
                                    child: child,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.24),
                                VitraTheme.accentBlue.withValues(alpha: 0.18),
                                Colors.black.withValues(alpha: 0.35),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.30),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: VitraTheme.accentBlue.withValues(alpha: 0.25),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.blur_on_rounded,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Vitra',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.1,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '4K Worlds • Anime • Studio',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Sleek Progress Pill
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 74),
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (_, __) {
                        final v = _progressController.value;
                        final statusText = v < 0.45
                            ? 'Connecting 4K galleries...'
                            : v < 0.85
                                ? 'Warming image cache...'
                                : 'Ready';
                        return Column(
                          children: [
                            Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: v.clamp(0.05, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    gradient: const LinearGradient(
                                      colors: [
                                        VitraTheme.accentBlue,
                                        VitraTheme.accentViolet,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: VitraTheme.accentBlue
                                            .withValues(alpha: 0.6),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              statusText,
                              style: const TextStyle(
                                color: VitraTheme.textMuted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 42),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashAtmospherePainter extends CustomPainter {
  final double angle;
  const _SplashAtmospherePainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.48);

    final glow1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF4F8BFF).withValues(alpha: 0.20),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center + Offset(math.cos(angle) * 55, math.sin(angle) * 40),
          radius: size.width * 0.58,
        ),
      );

    final glow2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF8B5CF6).withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center +
              Offset(math.cos(angle + math.pi) * 60, math.sin(angle + math.pi) * 45),
          radius: size.width * 0.52,
        ),
      );

    canvas.drawRect(Offset.zero & size, glow1);
    canvas.drawRect(Offset.zero & size, glow2);
  }

  @override
  bool shouldRepaint(covariant _SplashAtmospherePainter oldDelegate) =>
      oldDelegate.angle != angle;
}

class _RefractiveOrbPainter extends CustomPainter {
  final double angle;
  const _RefractiveOrbPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width * 0.44);

    // Rotating specular light halo
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          Colors.transparent,
          VitraTheme.accentBlue.withValues(alpha: 0.85),
          Colors.white.withValues(alpha: 0.9),
          VitraTheme.accentViolet.withValues(alpha: 0.7),
          Colors.transparent,
        ],
        stops: const [0.0, 0.25, 0.42, 0.65, 1.0],
      ).createShader(rect);

    canvas.drawCircle(center, size.width * 0.44, ringPaint);

    // Outer subtle orbital ring
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(center, size.width * 0.49, outerPaint);
  }

  @override
  bool shouldRepaint(covariant _RefractiveOrbPainter oldDelegate) =>
      oldDelegate.angle != angle;
}