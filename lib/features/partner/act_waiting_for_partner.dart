import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/partner_model.dart';
import '../../state/partner_state.dart';
import '../../widgets/bloom_dialog.dart';
import 'act_partner_dashboard.dart';
import 'widgets/partner_connection_dialog.dart';

/// Shown when user has generated a code and is waiting for partner to accept.
/// Automatically transitions to the dashboard the moment partner connects.
class WaitingForPartnerScreen extends StatefulWidget {
  const WaitingForPartnerScreen({Key? key}) : super(key: key);

  @override
  State<WaitingForPartnerScreen> createState() => _WaitingForPartnerScreenState();
}

class _WaitingForPartnerScreenState extends State<WaitingForPartnerScreen> {
  Timer? _pollTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (mounted) {
        context.read<PartnerState>().refreshPartnerData();
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _onConnected() {
    if (_navigated) return;
    _navigated = true;
    _pollTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PartnerDashboardScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final partnerState = context.watch<PartnerState>();
    final partner = partnerState.partner;
    final code = partner.myCode ?? '------';
    final expiryDays = partner.codeExpiryDaysLeft;

    if (partner.status == PartnerStatus.connected) {
      _onConnected();
    }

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
                      const Text(
                        'Partner Mode',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                      ),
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
                        fillPercentage: 0.5,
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
                                showBloomDialog(
                                  context: context,
                                  icon: Icons.link_off_rounded,
                                  iconColor: const Color(0xFFFF7E98),
                                  title: 'Cancel pairing?',
                                  description: "Your code will be removed and you'll need to generate a new one.",
                                  secondaryButtonLabel: 'Keep it',
                                  onSecondaryPressed: () => Navigator.pop(context),
                                  primaryButtonLabel: 'Cancel pairing',
                                  onPrimaryPressed: () async {
                                    _pollTimer?.cancel();
                                    await context.read<PartnerState>().disconnectPartner();
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                              child: const Text(
                                'Cancel pairing',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFD94F4F),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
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
