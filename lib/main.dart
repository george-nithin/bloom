import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'state/bloom_state.dart';
import 'state/yoga_state.dart';
import 'state/cycle_state.dart';
import 'state/pregnancy_state.dart';
import 'state/partner_state.dart';
import 'state/journal_state.dart';
import 'state/assessment_state.dart';
import 'features/doctors/services/appointment_service.dart';
import './features/home/act_shell.dart';
import './features/auth/act_login.dart';
import './features/auth/act_onboarding.dart';
import 'models/account_type.dart';
import './features/partner/act_partner_onboarding.dart';
import './features/partner/shell/act_partner_shell.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/push_notification_service.dart';
import 'theme/bloom_theme.dart';
import 'package:audio_service/audio_service.dart';
import 'services/tts_audio_handler.dart';
import 'services/ad_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
AudioHandler audioHandler = TtsAudioHandler();
final Stopwatch appStartupStopwatch = Stopwatch();

void main() async {
  appStartupStopwatch.start();
  WidgetsFlutterBinding.ensureInitialized();

  // Only run essential backend/auth initialization in parallel before runApp().
  // Non-essential SDKs (AdMob, AudioService, FCM) are deferred until after first frame.
  await Future.wait([
    Supabase.initialize(
      url: 'https://mzlrqjlcoyczztpkqikb.supabase.co',
      anonKey: 'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
    ).catchError((Object e) {
      debugPrint('Supabase initialization failed: $e');
      throw e;
    }),
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).catchError((Object e) {
      debugPrint('Firebase initialization failed: $e');
      return Firebase.apps.first;
    }),
  ]);

  debugPrint('[Startup] Pre-runApp init completed in ${appStartupStopwatch.elapsedMilliseconds}ms');
  runApp(const BloomApp());
}

class BloomApp extends StatefulWidget {
  const BloomApp({Key? key}) : super(key: key);

  @override
  State<BloomApp> createState() => _BloomAppState();
}

class _BloomAppState extends State<BloomApp> {
  late BloomState _state;
  late YogaState _yogaState;
  late CycleState _cycleState;
  late PregnancyState _pregnancyState;
  late PartnerState _partnerState;
  late JournalState _journalState;
  late AssessmentState _assessmentState;
  late AppointmentService _appointmentService;
  PushNotificationService? _pushService;
  bool _continueAsGuest = false;
  bool _wasLoggedIn = false;
  bool _firstMeaningfulScreenLogged = false;

  @override
  void initState() {
    super.initState();
    _state = BloomState();
    _yogaState = YogaState();
    _cycleState = CycleState();
    _pregnancyState = PregnancyState();
    _partnerState = PartnerState();
    _journalState = JournalState();
    _assessmentState = AssessmentState();
    _appointmentService = AppointmentService();
    _state.attachControllers(
      yoga: _yogaState,
      cycle: _cycleState,
      pregnancy: _pregnancyState,
      partner: _partnerState,
      journal: _journalState,
      assessment: _assessmentState,
    );
    _state.addListener(_onStateChange);

    // Defer non-essential SDKs until after the first frame is painted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[Startup] First frame rendered in ${appStartupStopwatch.elapsedMilliseconds}ms');
      _initDeferredServices();
    });
  }

  Future<void> _initDeferredServices() async {
    _pushService = PushNotificationService(navigatorKey, _state);
    // Run non-essential initializations concurrently in the background
    Future.wait<void>([
      AdService.instance.init(),
      _pushService!.initialize().catchError((Object e) {
        debugPrint('PushNotificationService init failed: $e');
      }),
      AudioService.init(
        builder: () => TtsAudioHandler(),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.bloom.audio',
          androidNotificationChannelName: 'Bloom Audio Playback',
          androidNotificationOngoing: true,
        ),
      ).then((handler) {
        audioHandler = handler;
      }).catchError((Object e) {
        debugPrint('AudioService init failed: $e');
      }),
    ]);
  }

  @override
  void dispose() {
    _pushService?.dispose();
    _state.removeListener(_onStateChange);
    _state.dispose();
    _yogaState.dispose();
    _cycleState.dispose();
    _pregnancyState.dispose();
    _partnerState.dispose();
    _journalState.dispose();
    _assessmentState.dispose();
    _appointmentService.dispose();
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: _state),
        ChangeNotifierProvider<YogaState>.value(value: _yogaState),
        ChangeNotifierProvider<CycleState>.value(value: _cycleState),
        ChangeNotifierProvider<PregnancyState>.value(value: _pregnancyState),
        ChangeNotifierProvider<PartnerState>.value(value: _partnerState),
        ChangeNotifierProvider<JournalState>.value(value: _journalState),
        ChangeNotifierProvider<AssessmentState>.value(value: _assessmentState),
        ChangeNotifierProvider<AppointmentService>.value(value: _appointmentService),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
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
          fontFamily: GoogleFonts.roboto().fontFamily,
          textTheme: GoogleFonts.robotoTextTheme(),
        ),
        home: Selector2<BloomState, PartnerState, AppRouteDestination>(
          selector: (_, bloom, partner) => resolveAppDestination(
            isInitialized: bloom.initialized,
            isAuthenticated: bloom.currentUser != null,
            isGuest: _continueAsGuest,
            isProfileLoading: bloom.isAccountTypeLoading,
            profileLoadError: bloom.profileLoadError,
            accountType: bloom.accountType,
            hasCompletedOnboarding: bloom.hasCompletedOnboarding,
            isPartnerConnected: partner.hasPartner || bloom.hasPartner,
          ),
          builder: (context, destination, child) {
            if (destination != AppRouteDestination.loading &&
                !_firstMeaningfulScreenLogged) {
              _firstMeaningfulScreenLogged = true;
              debugPrint(
                '[Startup] First meaningful screen ready in ${appStartupStopwatch.elapsedMilliseconds}ms',
              );
            }

            Widget activeWidget;
            switch (destination) {
              case AppRouteDestination.loading:
                activeWidget = const SplashScreen();
                break;
              case AppRouteDestination.login:
                activeWidget = LoginScreen(
                  onContinueAsGuest: () {
                    setState(() {
                      _continueAsGuest = true;
                    });
                  },
                );
                break;
              case AppRouteDestination.profileRecovery:
                activeWidget = const _ProfileRecoveryScreen();
                break;
              case AppRouteDestination.accountTypeSelection:
                activeWidget = const AccountTypeSelectionScreen();
                break;
              case AppRouteDestination.individualOnboarding:
                activeWidget = const OnboardingScreen();
                break;
              case AppRouteDestination.individualHome:
                activeWidget = const ShellScreen();
                break;
              case AppRouteDestination.partnerPairingRequired:
                activeWidget = const PartnerOnboardingScreen();
                break;
              case AppRouteDestination.partnerHome:
                activeWidget = const PartnerShellScreen();
                break;
            }

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 1.04, end: 1.0).animate(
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
      ),
    );
  }
}

class _ProfileRecoveryScreen extends StatelessWidget {
  const _ProfileRecoveryScreen();

  @override
  Widget build(BuildContext context) {
    final bloom = context.watch<BloomState>();
    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 56,
                color: BloomColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'Unable to load your account',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                bloom.profileLoadError ??
                    'Please check your internet connection and try again.',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: BloomColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              BloomDarkButton(
                label: 'Retry',
                onPressed: () => bloom.refreshAccountProfile(),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => bloom.signOut(),
                child: Text(
                  'Sign out',
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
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
  // Master entrance timeline: ribbons grow in first, then the logo + text
  // bloom into view in the middle where the two ribbons meet.
  late final AnimationController _entranceController;

  late final Animation<double> _purpleGrow;
  late final Animation<double> _orangeGrow;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;

  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  // Continuous ambient motion once settled: slow breathing + halo pulse.
  late final AnimationController _loopController;
  late final Animation<double> _breathe;
  late final Animation<double> _haloPulse;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Purple ribbon draws itself first.
    _purpleGrow = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );

    // Orange ribbon follows, slightly overlapping the purple one.
    _orangeGrow = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 0.8, curve: Curves.easeOutCubic),
    );

    // Logo blooms open once the ribbons have mostly grown in.
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 0.9, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.55, 0.85, curve: Curves.easeOut),
    );

    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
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
            colors: [Color(0xFFFDFDFF), Color(0xFFF3F6FF), Color(0xFFFDF7FB)],
            stops: [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Growing ribbon backdrop, drawn behind everything else.
            AnimatedBuilder(
              animation: _entranceController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _RibbonPainter(
                    purpleProgress: _purpleGrow.value,
                    orangeProgress: _orangeGrow.value,
                  ),
                );
              },
            ),

            // Centered logo, wordmark, tagline and loading dots — sitting
            // right where the two ribbons cross.
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Pulsing glow halo behind the flower
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _loopController,
                            _entranceController,
                          ]),
                          builder: (context, child) {
                            return Opacity(
                              opacity: _logoFade.value,
                              child: Transform.scale(
                                scale: _haloPulse.value,
                                child: Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: BloomColors.primary.withOpacity(
                                      0.16,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: BloomColors.primary.withOpacity(
                                          0.28,
                                        ),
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
                              opacity: _logoFade.value,
                              child: Transform.scale(
                                scale: _logoScale.value * settledScale,
                                child: child,
                              ),
                            );
                          },
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 140,
                            height: 140,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Text(
                        "Your Cycle Bestie",
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 2.5,
                          fontWeight: FontWeight.w600,
                          color: BloomColors.primary.withOpacity(0.60),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  FadeTransition(opacity: _textFade, child: const SplashDots()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple flat-vector poses used to sprinkle little "girls" along the
// ribbons, echoing the reference image without needing external art assets.
enum _FigurePose { yoga, sipping, skate, bike }

class _RibbonFigure {
  final double fraction; // 0..1 position along the ribbon's own path
  final _FigurePose pose;
  final Color topColor;
  const _RibbonFigure(this.fraction, this.pose, this.topColor);
}

// Draws two short winding ribbons anchored at opposite corners of the
// screen — purple across the top, orange across the bottom — each
// "growing" outward from its corner along an S-curved path. Both ribbons
// stay confined to the outer edges so the logo and wordmark in the middle
// stay clear and fully visible. A few small illustrated figures pop in
// along each ribbon as it draws past them.
class _RibbonPainter extends CustomPainter {
  final double purpleProgress;
  final double orangeProgress;

  _RibbonPainter({required this.purpleProgress, required this.orangeProgress});

  static const _purpleFigures = [
    _RibbonFigure(0.2, _FigurePose.yoga, Color(0xFFB98BDE)),
    _RibbonFigure(0.62, _FigurePose.sipping, Color(0xFFD6BBF7)),
  ];

  static const _orangeFigures = [
    _RibbonFigure(0.22, _FigurePose.skate, Color(0xFFFFD59E)),
    _RibbonFigure(0.65, _FigurePose.bike, Color(0xFFFFC1B0)),
  ];

  // Horizontal S-curve that sweeps from one side of the screen to the
  // other, staying within a narrow vertical band (near the top or bottom
  // edge) rather than crossing through the center of the screen.
  Path _horizontalRibbonPath({
    required Size size,
    required double startXFraction,
    required double endXFraction,
    required double centerYFraction,
    required double amplitudeFraction,
    required int waves,
    required bool startsUp,
  }) {
    final path = Path();
    final left = size.width * startXFraction;
    final right = size.width * endXFraction;
    final totalWidth = right - left;
    final segW = totalWidth / waves;
    final centerY = size.height * centerYFraction;
    final amplitude = size.height * amplitudeFraction;

    path.moveTo(left, centerY);
    double currentX = left;
    for (int i = 0; i < waves; i++) {
      final dir = (i.isEven == startsUp) ? -1 : 1;
      final controlY = centerY + dir * amplitude;
      final nextX = currentX + segW;
      path.cubicTo(
        currentX + segW * 0.22,
        controlY,
        currentX + segW * 0.78,
        controlY,
        nextX,
        centerY,
      );
      currentX = nextX;
    }
    return path;
  }

  void _drawGrowingRibbon(
    Canvas canvas,
    Size size,
    Path fullPath,
    double progress,
    List<Color> colors,
    double strokeWidthFraction,
    List<_RibbonFigure> figures,
  ) {
    if (progress <= 0) return;
    final metric = fullPath.computeMetrics().first;
    final total = metric.length;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * strokeWidthFraction
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: colors,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final drawPath = metric.extractPath(0, total * progress);
    canvas.drawPath(drawPath, paint);

    // Pop in any figures the ribbon has grown past, standing upright on
    // top of the ribbon surface.
    final strokeWidth = size.width * strokeWidthFraction;
    for (final figure in figures) {
      final figureProgress = ((progress - figure.fraction) / 0.14).clamp(
        0.0,
        1.0,
      );
      if (figureProgress <= 0) continue;
      final tangent = metric.getTangentForOffset(total * figure.fraction);
      if (tangent == null) continue;
      final base = tangent.position;
      final standingOn = Offset(base.dx, base.dy - strokeWidth * 0.5);
      final eased = Curves.easeOutBack.transform(figureProgress);
      final figureScale = (size.width / 375.0) * eased.clamp(0.0, 1.3);
      _drawFigure(
        canvas,
        standingOn,
        figure.pose,
        figureScale,
        figure.topColor,
      );
    }
  }

  void _drawFigure(
    Canvas canvas,
    Offset center,
    _FigurePose pose,
    double scale,
    Color topColor,
  ) {
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    const skin = Color(0xFFF0C6A0);
    const boardColor = Color(0xFF3B3B3B);
    final topPaint = Paint()..color = topColor;
    final headPaint = Paint()..color = skin;
    final limbPaint = Paint()
      ..color = skin
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final torso = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-5, -8, 10, 16),
      const Radius.circular(4),
    );

    switch (pose) {
      case _FigurePose.yoga:
        canvas.drawLine(const Offset(0, 6), const Offset(-8, 18), limbPaint);
        canvas.drawLine(const Offset(0, 6), const Offset(7, 20), limbPaint);
        canvas.drawRRect(torso, topPaint);
        canvas.drawLine(
          const Offset(-3, -6),
          const Offset(-10, -18),
          limbPaint,
        );
        canvas.drawLine(const Offset(3, -6), const Offset(10, -18), limbPaint);
        canvas.drawCircle(const Offset(0, -14), 5, headPaint);
        break;
      case _FigurePose.sipping:
        canvas.drawLine(const Offset(0, 6), const Offset(9, 10), limbPaint);
        canvas.drawLine(const Offset(9, 10), const Offset(9, 20), limbPaint);
        canvas.drawLine(const Offset(0, 6), const Offset(-9, 10), limbPaint);
        canvas.drawLine(const Offset(-9, 10), const Offset(-9, 20), limbPaint);
        canvas.drawRRect(torso, topPaint);
        canvas.drawLine(const Offset(3, -4), const Offset(9, 1), limbPaint);
        canvas.drawCircle(
          const Offset(10, -1),
          2,
          Paint()..color = Colors.white,
        );
        canvas.drawLine(const Offset(-3, -4), const Offset(-8, 4), limbPaint);
        canvas.drawCircle(const Offset(0, -14), 5, headPaint);
        break;
      case _FigurePose.skate:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9, 20, 18, 3),
            const Radius.circular(2),
          ),
          Paint()..color = boardColor,
        );
        canvas.drawLine(const Offset(0, 6), const Offset(-6, 19), limbPaint);
        canvas.drawLine(const Offset(0, 6), const Offset(6, 19), limbPaint);
        canvas.drawRRect(torso, topPaint);
        canvas.drawLine(const Offset(-4, -5), const Offset(-13, -8), limbPaint);
        canvas.drawLine(const Offset(4, -5), const Offset(13, -2), limbPaint);
        canvas.drawCircle(const Offset(0, -14), 5, headPaint);
        break;
      case _FigurePose.bike:
        final wheelPaint = Paint()
          ..color = boardColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawCircle(const Offset(-8, 22), 6, wheelPaint);
        canvas.drawCircle(const Offset(8, 22), 6, wheelPaint);
        canvas.drawLine(const Offset(0, 4), const Offset(-6, 20), limbPaint);
        canvas.drawLine(const Offset(0, 4), const Offset(6, 20), limbPaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -6, 10, 14),
            const Radius.circular(4),
          ),
          topPaint,
        );
        canvas.drawLine(const Offset(3, -3), const Offset(11, 2), limbPaint);
        canvas.drawLine(const Offset(-3, -3), const Offset(-5, 3), limbPaint);
        canvas.drawCircle(const Offset(1, -13), 5, headPaint);
        break;
    }

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Top ribbon: soft purple, growing in from the top-left corner and
    // sweeping toward the top-right, staying inside the top ~28% of the
    // screen so it never touches the center.
    final purplePath = _horizontalRibbonPath(
      size: size,
      startXFraction: -0.08,
      endXFraction: 1.08,
      centerYFraction: 0.14,
      amplitudeFraction: 0.09,
      waves: 2,
      startsUp: true,
    );
    _drawGrowingRibbon(
      canvas,
      size,
      purplePath,
      purpleProgress,
      const [Color(0xFFCBA6F7), Color(0xFF9B7BEE)],
      0.1,
      _purpleFigures,
    );

    // Bottom ribbon: warm orange fading toward coral, growing in from the
    // bottom-right corner and sweeping toward the bottom-left, staying
    // inside the bottom ~28% of the screen.
    final orangePath = _horizontalRibbonPath(
      size: size,
      startXFraction: -0.08,
      endXFraction: 1.08,
      centerYFraction: 0.86,
      amplitudeFraction: 0.09,
      waves: 2,
      startsUp: false,
    );
    _drawGrowingRibbon(
      canvas,
      size,
      orangePath,
      orangeProgress,
      const [Color(0xFFFFB870), Color(0xFFFF7E6B)],
      0.1,
      _orangeFigures,
    );
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.purpleProgress != purpleProgress ||
      oldDelegate.orangeProgress != orangeProgress;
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
                color: BloomColors.primary.withOpacity(opacity),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
