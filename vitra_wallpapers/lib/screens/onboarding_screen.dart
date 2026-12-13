import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../services/app_state_service.dart';
import '../widgets/glass_components.dart';
import 'main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _OnboardingData(
      badge: 'Pexels 4K & Bold Vibes',
      title: 'Curated Vibes That\nTransform Your Screen',
      subtitle:
          'Mix multiple vibe keywords, adjust keyword intensity, or switch into Bold Mode for glamorous portrait wallpapers.',
      gradientColors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF05070D)],
      glowColor: Color(0xFF7CB2FF),
      icon: Icons.auto_awesome_rounded,
      cta: 'Next',
    ),
    _OnboardingData(
      badge: 'Vitra Studio & Live Preview',
      title: 'Preview & Apply Directly\nTo Your Lock Screen',
      subtitle:
          'Test behind your real clock layout, fine-tune blur or OLED dimming in Studio, and apply directly to Home or Lock Screen.',
      gradientColors: [Color(0xFF3B0726), Color(0xFF140A1E), Color(0xFF05070D)],
      glowColor: Color(0xFFFF4D7D),
      icon: Icons.wallpaper_rounded,
      cta: 'Get Started',
    ),
  ];

  Future<void> _finishOnboarding() async {
    await VitraStateScope.of(context).completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _pages[_pageIndex];

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (idx) => setState(() => _pageIndex = idx),
            itemBuilder: (_, idx) {
              final page = _pages[idx];
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: page.gradientColors,
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 220),
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            page.glowColor.withValues(alpha: 0.38),
                            page.glowColor.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Icon(page.icon, size: 64, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ScaleTap(
                        onTap: _finishOnboarding,
                        child: GlassContainer(
                          borderRadius: 99,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          color: Colors.black.withValues(alpha: 0.42),
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GlassContainer(
                    borderRadius: 30,
                    padding: const EdgeInsets.all(24),
                    blur: 26,
                    color: const Color(0xFF0C111E).withValues(alpha: 0.86),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: current.glowColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: current.glowColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            current.badge,
                            style: TextStyle(
                              color: current.glowColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            current.title,
                            key: ValueKey(current.title),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            current.subtitle,
                            key: ValueKey(current.subtitle),
                            style: const TextStyle(
                              color: VitraTheme.textSecondary,
                              fontSize: 13.5,
                              height: 1.48,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Row(
                              children: List.generate(_pages.length, (i) {
                                final active = i == _pageIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: active ? 24 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? current.glowColor
                                        : Colors.white.withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                );
                              }),
                            ),
                            const Spacer(),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: current.glowColor,
                                foregroundColor: _pageIndex == 1
                                    ? Colors.white
                                    : const Color(0xFF060A13),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              onPressed: () {
                                if (_pageIndex < _pages.length - 1) {
                                  _pageController.nextPage(
                                    duration: const Duration(milliseconds: 420),
                                    curve: Curves.easeOutCubic,
                                  );
                                } else {
                                  _finishOnboarding();
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    current.cta,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (_pageIndex == 0) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.arrow_forward_rounded, size: 17),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final String badge;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color glowColor;
  final IconData icon;
  final String cta;

  const _OnboardingData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.glowColor,
    required this.icon,
    required this.cta,
  });
}