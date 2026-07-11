import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';

/// Shown after user taps "Send my code" — waiting for partner to accept
class CodeSentSuccessScreen extends StatelessWidget {
  final BloomState state;
  const CodeSentSuccessScreen({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFD6DF), Color(0xFFFFF5F8), Colors.white],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Mailbox illustration (emoji-based)
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('💌', style: TextStyle(fontSize: 90)),
                      ),
                      const SizedBox(height: 40),

                      Text("You're all set!",
                          style: GoogleFonts.outfit(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF2D1B14))),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          "Once your partner enters the code and sets up the account, you'll both stay effortlessly connected.",
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              color: const Color(0xFF6B5B5B),
                              height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

                // Done button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          // Since we sent the code, we remain in waitingForPartner state.
                          // Pop all the way back to root
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6))],
                          ),
                          alignment: Alignment.center,
                          child: Text('Done',
                              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
