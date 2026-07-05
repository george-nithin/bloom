import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'state/bloom_state.dart';
import 'screens/shell_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/bloom_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://mzlrqjlcoyczztpkqikb.supabase.co',
    anonKey: 'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  runApp(const BloomApp());
}

class BloomApp extends StatefulWidget {
  const BloomApp({Key? key}) : super(key: key);

  @override
  State<BloomApp> createState() => _BloomAppState();
}

class _BloomAppState extends State<BloomApp> {
  late BloomState _state;
  bool _showSplash = true;
  bool _continueAsGuest = false;
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _state = BloomState();
    _state.addListener(_onStateChange);

    // Hold splash screen for 2.2 seconds to let the bloom animation play out
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    final isLoggedIn = _state.currentUser != null;
    if (_wasLoggedIn && !isLoggedIn) {
      setState(() {
        _continueAsGuest = false;
      });
    }
    _wasLoggedIn = isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloom — Your Cycle Bestie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: BloomColors.scaffoldBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: BloomColors.primary,
          primary: BloomColors.primary,
          secondary: BloomColors.gradientBottom,
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme),
      ),
      home: AnimatedBuilder(
        animation: _state,
        builder: (context, child) {
          final isReady = _state.initialized && !_showSplash;
          final isLoggedIn = _state.currentUser != null;

          Widget activeWidget;
          if (!isReady) {
            activeWidget = const SplashScreen();
          } else if (isLoggedIn || _continueAsGuest) {
            if (!_state.hasCompletedOnboarding) {
              activeWidget = OnboardingScreen(state: _state);
            } else {
              activeWidget = ShellScreen(state: _state);
            }
          } else {
            activeWidget = LoginScreen(
              state: _state,
              onContinueAsGuest: () {
                setState(() {
                  _continueAsGuest = true;
                });
              },
            );
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1.08, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
                  child: child,
                ),
              );
            },
            child: activeWidget,
          );
        },
      ),
    );
  }
}


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Entrance: flower blooms open with a scale + rotate + fade.
  late final AnimationController _entranceController;
  late final Animation<double> _bloomScale;
  late final Animation<double> _bloomRotate;
  late final Animation<double> _bloomFade;

  // Text reveal, staggered after the bloom.
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  // Continuous ambient motion once settled: slow breathing + halo pulse + ring rotation.
  late final AnimationController _loopController;
  late final Animation<double> _breathe;
  late final Animation<double> _haloPulse;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _bloomScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.2,
          end: 1.12,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.12,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_entranceController);

    _bloomRotate = Tween<double>(begin: -0.35, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _bloomFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );

    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _breathe = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _loopController, curve: Curves.easeInOut),
    );

    _haloPulse = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _loopController, curve: Curves.easeInOut),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              BloomColors.gradientTop,
              BloomColors.gradientMid,
              BloomColors.gradientBottom,
            ],
            stops: [0.0, 0.5, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Slowly rotating outer ring, purely decorative ambience
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _loopController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _loopController.value * 2 * 3.14159,
                        child: child,
                      );
                    },
                    child: CustomPaint(
                      size: const Size(150, 150),
                      painter: _DashedRingPainter(
                        color: Colors.white.withOpacity(0.35),
                      ),
                    ),
                  ),

                  // Pulsing glow halo behind the flower
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _loopController,
                      _entranceController,
                    ]),
                    builder: (context, child) {
                      return Opacity(
                        opacity: _bloomFade.value,
                        child: Transform.scale(
                          scale: _haloPulse.value,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.35),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // The blooming flower logo itself
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _entranceController,
                      _loopController,
                    ]),
                    builder: (context, child) {
                      final settledScale = _entranceController.isCompleted
                          ? _breathe.value
                          : 1.0;
                      return Opacity(
                        opacity: _bloomFade.value,
                        child: Transform.rotate(
                          angle: _bloomRotate.value,
                          child: Transform.scale(
                            scale: _bloomScale.value * settledScale,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 72,
                      height: 72,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _textFade,
              child: SlideTransition(
                position: _textSlide,
                child: Text(
                  "Bloom",
                  style: GoogleFonts.caveat(
                    fontSize: 58,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            FadeTransition(
              opacity: _textFade,
              child: SlideTransition(
                position: _textSlide,
                child: const Text(
                  "YOUR CYCLE BESTIE",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 34),
            FadeTransition(opacity: _textFade, child: const SplashDots()),
          ],
        ),
      ),
    );
  }
}

// Decorative dashed ring drawn behind the flower logo, rotating slowly.
class _DashedRingPainter extends CustomPainter {
  final Color color;
  _DashedRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const dashCount = 16;
    const gapFraction = 0.5; // half dash, half gap

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (i / dashCount) * 2 * 3.14159;
      final sweep = (2 * 3.14159 / dashCount) * gapFraction;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

class SplashDots extends StatefulWidget {
  const SplashDots({Key? key}) : super(key: key);

  @override
  State<SplashDots> createState() => _SplashDotsState();
}

class _SplashDotsState extends State<SplashDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double delay = index * 0.15;
            final double value = ((_controller.value - delay) % 1.0);
            final double scale =
                1.0 + 0.5 * (1.0 - (value - 0.5).abs() * 2.0).clamp(0.0, 1.0);
            final double opacity =
                0.3 + 0.7 * (1.0 - (value - 0.5).abs() * 2.0).clamp(0.0, 1.0);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              transform: Matrix4.identity()..scale(scale),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(opacity),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
