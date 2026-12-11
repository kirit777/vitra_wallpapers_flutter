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
      badge: '4K & Live Motion',
      title: 'Curated Packs That\nMove With You',
      subtitle:
          'Explore hand-picked 4K collections, liquid glass refractions, anime worlds, and dark minimal spatial packs.',
      imageUrl:
          'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=800&auto=format&fit=crop',
      cta: 'Next',
    ),
    _OnboardingData(
      badge: 'Depth Effect & Preview',
      title: 'Preview Behind\nYour Lock Screen',
      subtitle:
          'Test every wallpaper behind your live lock screen clock and home layout before saving or scheduling auto-rotate.',
      imageUrl:
          'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800&auto=format&fit=crop',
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
            itemBuilder: (_, idx) => VitraCachedImage(
              imageUrl: _pages[idx].imageUrl,
              fit: BoxFit.cover,
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                    VitraTheme.bgDark.withValues(alpha: 0.94),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: _finishOnboarding,
                        child: GlassContainer(
                          borderRadius: 99,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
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
                    borderRadius: 28,
                    padding: const EdgeInsets.all(22),
                    blur: 24,
                    color: const Color(0xFF101522).withValues(alpha: 0.84),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: VitraTheme.accentBlue.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            current.badge,
                            style: const TextStyle(
                              color: VitraTheme.accentBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            current.title,
                            key: ValueKey(current.title),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              height: 1.18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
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
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Row(
                              children: List.generate(_pages.length, (i) {
                                final active = i == _pageIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: active ? 22 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? VitraTheme.accentBlue
                                        : Colors.white.withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                );
                              }),
                            ),
                            const Spacer(),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: VitraTheme.accentBlue,
                                foregroundColor: const Color(0xFF070B14),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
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
                                      fontWeight: FontWeight.w700,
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
  final String imageUrl;
  final String cta;

  const _OnboardingData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.cta,
  });
}