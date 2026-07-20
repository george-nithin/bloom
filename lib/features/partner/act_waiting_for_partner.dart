import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import 'widgets/partner_connection_dialog.dart';
import 'dart:ui';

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
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Liquid Background Blobs
          Positioned(top: -100, right: -50, child: _LiquidBlob(size: 300, color1: const Color(0xFFFFB7C5), color2: const Color(0xFFD97FB0))),
          Positioned(bottom: -50, left: -50, child: _LiquidBlob(size: 250, color1: const Color(0xFFE0C3FC), color2: const Color(0xFF8EC5FC))),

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
                      const Text('Partner Mode',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
                    ],
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: PartnerConnectionDialog(
                        activeTab: PartnerDialogTab.waiting,
                        title: 'Waiting for partner...',
                        subtitle: "Once they enter your code, you'll both be connected automatically.",
                        code: code,
                        fillPercentage: 0.5, // 50% fill for waiting
                        customContent: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Expires in $expiryDays days',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFFC5C82)),
                              ),
                            ),
                            const SizedBox(height: 24),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                    title: const Text('Cancel pairing?', style: TextStyle(fontWeight: FontWeight.bold)),
                                    content: const Text("Your code will be removed and you'll need to generate a new one.", style: TextStyle(fontSize: 14)),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep it', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold))),
                                      TextButton(
                                        onPressed: () async {
                                          await state.disconnectPartner();
                                          if (!ctx.mounted) return;
                                          Navigator.pop(ctx);
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Cancel pairing', style: TextStyle(color: Color(0xFFD94F4F), fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Text('Cancel pairing',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFD94F4F), decoration: TextDecoration.underline)),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _LiquidBlob extends StatelessWidget {
  final double size;
  final Color color1;
  final Color color2;

  const _LiquidBlob({required this.size, required this.color1, required this.color2});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color1.withValues(alpha: 0.6), color2.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}
