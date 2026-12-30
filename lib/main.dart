import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'services/app_update_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
AudioHandler audioHandler = TtsAudioHandler();
final Stopwatch appStartupStopwatch = Stopwatch();

// The splash animation lasts ~2.6s. Keep it on screen at least this long so
// the wink / ray blast always plays in full, even if the app loads faster.
const Duration kMinSplashDuration = Duration(milliseconds: 2600);

void main() async {
  appStartupStopwatch.start();
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Only run essential backend/auth initialization before runApp().
  // Non-essential SDKs (Firebase/FCM, AdMob, AudioService) are nonfatal so
  // missing Firebase config or offline startup never crashes launch.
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
    )
        .timeout(const Duration(seconds: 4))
        .then<FirebaseApp?>((app) => app)
        .catchError((Object e) {
      debugPrint('Firebase initialization failed (nonfatal): $e');
      return Firebase.apps.isNotEmpty ? Firebase.apps.first : null;
    }),
  ]);

  debugPrint(
    '[Startup] Pre-runApp init completed in ${appStartupStopwatch.elapsedMilliseconds}ms',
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
  bool _minSplashDone = false;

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

    // Keep the splash visible until its animation has finished playing.
    Future.delayed(kMinSplashDuration, () {
      if (mounted) {
        setState(() {
          _minSplashDone = true;
        });
        AppUpdateService.checkAndPromptUpdate(navigatorKey);
      }
    });

    // Defer non-essential SDKs until after the first frame is painted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
        '[Startup] First frame rendered in ${appStartupStopwatch.elapsedMilliseconds}ms',
      );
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
          )
          .then((handler) {
            audioHandler = handler;
          })
          .catchError((Object e) {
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
        ChangeNotifierProvider<AppointmentService>.value(
          value: _appointmentService,
        ),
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
            // Hold the splash only during the initial app launch.
            final isInitialSplash =
                !_firstMeaningfulScreenLogged &&
                (destination == AppRouteDestination.loading || !_minSplashDone);

            if (!isInitialSplash && !_firstMeaningfulScreenLogged) {
              _firstMeaningfulScreenLogged = true;
              debugPrint(
                '[Startup] First meaningful screen ready in ${appStartupStopwatch.elapsedMilliseconds}ms',
              );
            }

            Widget activeWidget;
            if (isInitialSplash) {
              activeWidget = const SplashScreen();
            } else {
              switch (destination) {
                case AppRouteDestination.loading:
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
            }

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 1.04, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ),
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

// ═══════════════════════════════════════════════════════════════════════════
//  ANIMATED SPLASH SCREEN (~2.6s)
//
//  0.00 - 0.18  logo pops in (overshoot)
//  0.18 - 0.30  logo SHRINKS (anticipation, little tilt)
//  0.30 - 0.42  logo BLASTS back out + rays, shock ring and sparkles burst
//  0.55 - 0.78  logo WINKS (right eye)
//  0.62 - 0.90  "Bloom" wordmark + tagline slide in
//
//  Asset: assets/images/logo.png  (the new pink logo)
// ═══════════════════════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const double _logoSize = 170;

  late final AnimationController _c;
  late final Animation<double> _scale;
  late final Animation<double> _tilt;
  late final Animation<double> _wink;
  late final Animation<double> _burst;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: kMinSplashDuration);

    // pop -> shrink -> blast -> settle
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.1,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.1,
          end: 0.78,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.78,
          end: 1.18,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.18,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 13,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 45),
    ]).animate(_c);

    // playful wobble during shrink/blast
    _tilt = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 18),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.10), weight: 12),
      TweenSequenceItem(tween: Tween(begin: -0.10, end: 0.06), weight: 12),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.06,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 13,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 45),
    ]).animate(_c);

    // 0 = eye open, 1 = eye closed
    _wink = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 55),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 7,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 6),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 8,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 24),
    ]).animate(_c);

    _burst = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.30, 0.85, curve: Curves.easeOutCubic),
    );

    _textFade = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.62, 0.90, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _c,
            curve: const Interval(0.62, 0.90, curve: Curves.easeOutCubic),
          ),
        );

    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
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
            colors: [Color(0xFFFFFAFC), Color(0xFFFFEAF2), Color(0xFFFFDCEA)],
            stops: [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 300,
                height: 300,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // soft glow that swells on the blast
                        Opacity(
                          opacity: (math.sin(
                            _burst.value * math.pi,
                          )).clamp(0.0, 1.0),
                          child: Container(
                            width: _logoSize * 1.1,
                            height: _logoSize * 1.1,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFFF6FA8,
                                  ).withOpacity(0.45),
                                  blurRadius: 60,
                                  spreadRadius: 18,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // rays + ring + sparkles
                        CustomPaint(
                          size: const Size(300, 300),
                          painter: _BurstPainter(
                            progress: _burst.value,
                            logoRadius: _logoSize / 2,
                          ),
                        ),

                        // the logo
                        Transform.rotate(
                          angle: _tilt.value,
                          child: Transform.scale(
                            scale: _scale.value,
                            child: SizedBox(
                              width: _logoSize,
                              height: _logoSize,
                              child: Stack(
                                children: [
                                  Image.asset(
                                    'assets/images/logo.png',
                                    width: _logoSize,
                                    height: _logoSize,
                                  ),
                                  CustomPaint(
                                    size: const Size(_logoSize, _logoSize),
                                    painter: _WinkPainter(_wink.value),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              FadeTransition(
                opacity: _textFade,
                child: SlideTransition(
                  position: _textSlide,
                  child: Column(
                    children: [
                      Text(
                        'Bloom',
                        style: GoogleFonts.poppins(
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFF2528F),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'YOUR CYCLE BESTIE',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFF2528F).withOpacity(0.6),
                        ),
                      ),
                    ],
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

/// Covers the logo's right eye and draws a happy "^" wink on top.
/// Eye position is measured from the logo artwork (59% across, 62% down).
class _WinkPainter extends CustomPainter {
  final double t; // 0 open .. 1 closed
  _WinkPainter(this.t);

  // Colour of the pink body right around the eyes. Tweak if you see a
  // slight patch when the eye closes.
  static const Color _bodyPink = Color(0xFFFB83B4);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.01) return;
    final cx = size.width * 0.592;
    final cy = size.height * 0.620;
    final r = size.width * 0.118;

    // hide the open eye (soft edge so it blends in)
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = _bodyPink.withOpacity(t)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // happy closed-eye arc
    final path = Path()
      ..moveTo(cx - r * 0.85, cy + r * 0.25)
      ..quadraticBezierTo(cx, cy - r * 0.95, cx + r * 0.85, cy + r * 0.25);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFF1F7).withOpacity(t)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.width * 0.034,
    );
  }

  @override
  bool shouldRepaint(covariant _WinkPainter old) => old.t != t;
}

/// Rays shooting outward, a shock ring, and little sparkles.
class _BurstPainter extends CustomPainter {
  final double progress; // 0..1
  final double logoRadius;
  _BurstPainter({required this.progress, required this.logoRadius});

  static const _colors = [
    Color(0xFFFF6FA8), // pink
    Color(0xFFFFC857), // gold
    Color(0xFFC9A7F5), // lilac
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final p = progress;
    final fade = (1.0 - p * p).clamp(0.0, 1.0);

    // shock ring
    canvas.drawCircle(
      center,
      logoRadius + 130 * p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * (1 - p)
        ..color = const Color(0xFFFF6FA8).withOpacity(0.55 * (1 - p)),
    );

    // rays: a "dash" that travels outward and thins away
    const rays = 16;
    final head = Curves.easeOutCubic.transform(p);
    final tail = ((p - 0.25) / 0.75).clamp(0.0, 1.0);
    final r0 = logoRadius * 0.95;
    const span = 120.0;
    for (int i = 0; i < rays; i++) {
      final a = i * 2 * math.pi / rays + math.pi / rays;
      final long = i.isEven ? 1.0 : 0.65;
      final s = r0 + span * long * tail;
      final e = r0 + 14 + span * long * head;
      if (e <= s) continue;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * s,
        center + dir * e,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 7 * (1 - p * 0.5)
          ..color = _colors[i % _colors.length].withOpacity(fade),
      );
    }

    // sparkles
    final rnd = math.Random(7);
    for (int i = 0; i < 18; i++) {
      final a = rnd.nextDouble() * 2 * math.pi;
      final dist = logoRadius + 20 + rnd.nextDouble() * 70;
      final d = dist + 60 * Curves.easeOutQuad.transform(p);
      final sz = (4 + rnd.nextDouble() * 7) * (1 - p * 0.6);
      final pos = center + Offset(math.cos(a), math.sin(a)) * d;
      final paint = Paint()
        ..color = _colors[i % _colors.length].withOpacity(fade);
      if (i % 3 == 0) {
        canvas.drawCircle(pos, sz * 0.45, paint);
      } else {
        _sparkle(canvas, pos, sz, paint);
      }
    }
  }

  void _sparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.progress != progress;
}
