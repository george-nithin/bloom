import 'package:flutter/material.dart';
import '../../widgets/global_gradient_background.dart';
import '../widgets/dotted_action_button.dart';
import 'act_log_history.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import 'package:provider/provider.dart';

class LogSuccessScreen extends StatelessWidget {

  const LogSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlobalGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // Animated success icon
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5CCFF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE5CCFF).withOpacity(0.5),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 48),
                
                const Text(
                  "Log Added Successfully!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D1B14),
                    fontFamily: 'Outfit',
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 16),
                
                const Text(
                  "Your daily health log has been securely saved. Keep logging every day for better insights!",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF6B5E59),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const Spacer(),
                
                DottedActionButton(
                  text: "View Log History",
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LogHistoryScreen(),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 16),
                
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Go back to calendar
                  },
                  child: const Text(
                    "Return to Calendar",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
