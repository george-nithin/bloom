import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import 'act_pairing_code.dart';

/// Shown when user has sent code and is waiting for partner to accept
class WaitingForPartnerScreen extends StatelessWidget {
  final BloomState state;
  const WaitingForPartnerScreen({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final partner = state.partner;
    final code = partner.myCode ?? '------';
    final expiryDays = partner.codeExpiryDaysLeft;

    return Scaffold(
      backgroundColor: const Color(0xFFF0ECFF),
      body: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _Blob(size: 220)),
          Positioned(bottom: 80, left: -40, child: _Blob(size: 160, opacity: 0.25)),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text('Partner Mode',
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),

                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3CD),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8, height: 8,
                                decoration: const BoxDecoration(color: Color(0xFFF5A623), shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Text('Waiting for partner',
                                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF8A6D00))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Animated waiting illustration
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const _PulsingHeart(),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Code sent! Waiting for ${partner.partnerName ?? 'your partner'}...',
                          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Once they enter your code, you'll both be connected automatically.",
                          style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFFA89B94), height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // Code reminder card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            children: [
                              Text('YOUR CODE', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94), letterSpacing: 1.5)),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: code.split('').map((c) => Container(
                                  width: 38, height: 44,
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8F0FF),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(c, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF7C3AED))),
                                )).toList(),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Expires in $expiryDays days',
                                style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFFC5C82)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Steps reminder
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F0FF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Remind your partner to:',
                                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF7C3AED))),
                              const SizedBox(height: 8),
                              _RemindStep(step: '1', text: 'Download the Bloom app'),
                              _RemindStep(step: '2', text: 'Open Partner Mode'),
                              _RemindStep(step: '3', text: "Tap 'Enter code from partner' and type your code"),
                            ],
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom CTA
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: const Color(0xFFF0ECFF).withOpacity(0.96),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Resend code
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => PairingCodeScreen(state: state))),
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6))],
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text('View / Resend code',
                              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Cancel
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: Text('Cancel pairing?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                          content: Text("Your code will be removed and you'll need to generate a new one.", style: GoogleFonts.outfit(fontSize: 14)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Keep it', style: GoogleFonts.outfit(color: const Color(0xFF7C3AED), fontWeight: FontWeight.bold))),
                            TextButton(
                              onPressed: () async {
                                await state.disconnectPartner();
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                Navigator.pop(context);
                              },
                              child: Text('Cancel pairing', style: GoogleFonts.outfit(color: const Color(0xFFD94F4F), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text('Cancel pairing',
                        style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFD94F4F), decoration: TextDecoration.underline)),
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

class _RemindStep extends StatelessWidget {
  final String step;
  final String text;
  const _RemindStep({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 20, height: 20,
            decoration: const BoxDecoration(color: Color(0xFF7C3AED), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(step, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF2D1B14)))),
        ],
      ),
    );
  }
}

class _PulsingHeart extends StatefulWidget {
  const _PulsingHeart();
  @override
  State<_PulsingHeart> createState() => _PulsingHeartState();
}

class _PulsingHeartState extends State<_PulsingHeart> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.9, end: 1.1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _anim,
      child: const Text('💕', style: TextStyle(fontSize: 70)),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, this.opacity = 0.45});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFFFF9BAB), const Color(0xFFFF9BAB).withOpacity(0)]),
        ),
      ),
    );
  }
}
