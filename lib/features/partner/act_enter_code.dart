import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';
import '../../state/partner_state.dart';
import 'shell/act_partner_shell.dart';

/// Screen for entering a code received from a partner
class EnterCodeScreen extends StatefulWidget {
  const EnterCodeScreen({Key? key}) : super(key: key);

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _nameCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  String get _code => _controllers.map((c) => c.text.toUpperCase()).join();

  bool get _isCodeFull => _code.length == 6 && !_code.contains('');

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (!_isCodeFull) {
      setState(() => _error = 'Please enter all 6 characters of the code.');
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = "Please enter your partner's name.");
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    try {
      final success = await context.read<PartnerState>().enterPartnerCode(
        _code,
        _nameCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _loading = false);

      if (!success) {
        setState(() => _error = 'Something went wrong. Please try again.');
        return;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceAll('Exception:', '');
      });
      return;
    }

    // Show connected confirmation
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              _PartnerConnectedScreen(partnerName: _nameCtrl.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: BloomColors.textDark,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    "Enter partner's code",
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    const Text('', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 20),
                    Text(
                      'Connect with your partner',
                      style: GoogleFonts.roboto(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: BloomColors.textDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isPartnerUser
                          ? "Enter the 6-character code shared by an individual Bloom user"
                          : "Enter the 6-character code shared from a partner account",
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        color: BloomColors.textMuted,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // Code input boxes
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (i) {
                        return Container(
                          width: 44,
                          height: 56,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: BloomColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _controllers[i].text.isNotEmpty
                                  ? BloomColors.primary
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _controllers[i],
                            focusNode: _focusNodes[i],
                            textAlign: TextAlign.center,
                            textCapitalization: TextCapitalization.characters,
                            maxLength: 1,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: BloomColors.textDark,
                            ),
                            decoration: const InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (v) {
                              setState(() {});
                              if (v.isNotEmpty && i < 5) {
                                _focusNodes[i + 1].requestFocus();
                              } else if (v.isEmpty && i > 0) {
                                _focusNodes[i - 1].requestFocus();
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 28),

                    // Partner name
                    Container(
                      decoration: BoxDecoration(
                        color: BloomColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(
                          labelText: "Partner's name",
                          labelStyle: TextStyle(color: BloomColors.textMuted),
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: BloomColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.transparent,
                        ),
                        style: const TextStyle(color: BloomColors.textDark),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),

                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE8ED),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFD94F4F),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFD94F4F),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 48),

                    _loading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: BloomColors.primary,
                            ),
                          )
                        : Opacity(
                            opacity: _isCodeFull ? 1.0 : 0.5,
                            child: BloomDarkButton(
                              label: 'Connect with partner',
                              onPressed: _isCodeFull ? _connect : null,
                            ),
                          ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Partner connected confirmation
// ─────────────────────────────────────────────────────────────────────────────
class _PartnerConnectedScreen extends StatelessWidget {
  final String partnerName;
  const _PartnerConnectedScreen({required this.partnerName});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return BloomGradientScaffold(
      soft: false,
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const Text('', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            Text(
              "You're connected!",
              style: GoogleFonts.roboto(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "You and $partnerName are now connected on Bloom. You'll both stay in sync, together.",
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  color: BloomColors.textDark.withOpacity(0.7),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: BloomDarkButton(
                label: "Let's go!",
                onPressed: () {
                  final isPartner = context.read<BloomState>().isPartnerUser;
                  if (isPartner) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const PartnerShellScreen(),
                      ),
                      (route) => false,
                    );
                  } else {
                    // Individual users stay in their own Individual shell
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, this.opacity = 0.5});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              const Color(0xFFFF9BAB),
              const Color(0xFFFF9BAB).withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}
