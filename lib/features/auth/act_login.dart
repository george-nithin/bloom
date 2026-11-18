import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_components.dart';
import '../../services/analytics_service.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onContinueAsGuest;

  const LoginScreen({
    Key? key,
    required this.onContinueAsGuest}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _loading = true;
    });
    debugPrint("[Auth Debug] === _handleGoogleSignIn Button Clicked ===");
    try {
      final success = await context.read<BloomState>().signInWithGoogle();
      debugPrint("[Auth Debug] signInWithGoogle completed with result: $success");
      if (success) {
        // Log login event with profile data
        AnalyticsService.logLogin(
          cyclePhase: context.read<BloomState>().cycInfo().phase,
          weight: context.read<BloomState>().weight,
          height: context.read<BloomState>().height,
        );
      }
    } catch (e, stack) {
      debugPrint("[Auth Debug] _handleGoogleSignIn Caught Error: $e");
      debugPrint("[Auth Debug] Stack: $stack");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Sign in failed: ${e.toString()}"),
            duration: const Duration(seconds: 6),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 24.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Glowing orb logo
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.4),
                        blurRadius: 36,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 64,
                    height: 64,
                  ),
                ),
                const SizedBox(height: 24),


                // Subtitle
                Text(
                  "your cycle bestie",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                // Welcome Pitch
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    "Sign in with Google to sync your logs, habits, and hardcover diaries automatically.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ),

                const Spacer(),

                // Sign In Button with Morphing Loading Animation
                BloomMorphingLoadingButton(
                  label: "Continue with Google",
                  loading: _loading,
                  onPressed: _handleGoogleSignIn,
                  height: 56,
                  backgroundColor: const Color(0xFF2D1B14),
                  icon: Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1024px-Google_%22G%22_logo.svg.png',
                    height: 18,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.login,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                  // Guest Button
                  TextButton(
                    onPressed: widget.onContinueAsGuest,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                      minimumSize: const Size(double.infinity, 44),
                    ),
                    child: const Text(
                      "Continue as Guest",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white60,
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
