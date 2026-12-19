import'package:flutter/material.dart';
import'package:google_fonts/google_fonts.dart';
import'../../state/bloom_state.dart';
import'../../theme/bloom_theme.dart';
import'package:provider/provider.dart';
import'../../state/partner_state.dart';

import'shell/act_partner_shell.dart';

class PartnerOnboardingScreen extends StatefulWidget {
  const PartnerOnboardingScreen({Key? key}) : super(key: key);

  @override
  State<PartnerOnboardingScreen> createState() => _PartnerOnboardingScreenState();
}

class _PartnerOnboardingScreenState extends State<PartnerOnboardingScreen> {
  final PageController _page = PageController();
  int _step = 0;

  final _myNameCtrl = TextEditingController();
  final _herNameCtrl = TextEditingController();
  final List<TextEditingController> _codeCtrl = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _codeFocus = List.generate(6, (_) => FocusNode());

  bool _loading = false;
  String? _error;

  String get _code => _codeCtrl.map((c) => c.text.toUpperCase()).join();

  @override
  void dispose() {
    _page.dispose();
    _myNameCtrl.dispose();
    _herNameCtrl.dispose();
    for (final c in _codeCtrl) c.dispose();
    for (final f in _codeFocus) f.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_myNameCtrl.text.trim().isEmpty) { setState(() => _error ='Please enter your name.'); return; }
    if (_herNameCtrl.text.trim().isEmpty) { setState(() => _error ="Please enter your partner's name."); return; }
    if (_code.length != 6) { setState(() => _error ='Please enter the full 6-digit code.'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final partnerState = context.read<PartnerState>();
      final ok = await partnerState.completePartnerOnboarding(
        _code,
        _myNameCtrl.text.trim(),
        _herNameCtrl.text.trim(),
      );
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _loading = false;
          _error = partnerState.lastPairingError ??
              'Invalid or expired code. Please check and try again.';
        });
        return;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception:', '').trim();
      });
      return;
    }

    // Only transition to PartnerShellScreen after confirmed pairing
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PartnerShellScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return BloomGradientScaffold(
      soft: true, // Use soft screen gradient like other content screens
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_step > 0) {
                        _page.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        context.read<BloomState>().signOut();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: BloomColors.surface, shape: BoxShape.circle),
                      child: Icon(
                        _step == 0 && !Navigator.canPop(context)
                            ? Icons.logout_rounded
                            : Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: List.generate(2, (i) => Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 6,
                          margin: EdgeInsets.only(right: i == 0 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: i <= _step ? BloomColors.primary : Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      )),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() { _step = i; _error = null; }),
                children: [_buildStep1(), _buildStep2()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                Text('Hey there!', style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.w900, color: BloomColors.textDark)),
                const SizedBox(height: 8),
                Text("Let's set up your partner view", style: GoogleFonts.roboto(fontSize: 16, color: BloomColors.textMuted)),
                const SizedBox(height: 48),
                _ModernInput(controller: _myNameCtrl, hint:'Your name', icon: Icons.person_outline_rounded),
                const SizedBox(height: 16),
                _ModernInput(controller: _herNameCtrl, hint:"Her name (your partner's name)", icon: Icons.favorite_border_rounded),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFD94F4F), size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(fontSize: 13, color: Color(0xFFD94F4F)))),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                BloomDarkButton(
                  label:'Continue',
                  onPressed: () {
                    if (_myNameCtrl.text.trim().isEmpty) { setState(() => _error ='Please enter your name.'); return; }
                    if (_herNameCtrl.text.trim().isEmpty) { setState(() => _error ="Please enter your partner's name."); return; }
                    setState(() => _error = null);
                    _page.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                Text('Enter her code', style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.w900, color: BloomColors.textDark)),
                const SizedBox(height: 8),
                Text('Ask her to share her 6-digit partner code from the Bloom app', style: GoogleFonts.roboto(fontSize: 15, color: BloomColors.textMuted, height: 1.5)),
                const SizedBox(height: 48),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) => _CodeBox(ctrl: _codeCtrl[i], focus: _codeFocus[i], onChanged: (v) {
                    if (v.isNotEmpty && i < 5) _codeFocus[i + 1].requestFocus();
                    setState(() {});
                  })),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFD94F4F), size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(fontSize: 13, color: Color(0xFFD94F4F)))),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                _loading 
                  ? const Center(child: CircularProgressIndicator(color: BloomColors.primary))
                  : BloomDarkButton(
                      label:'Connect & Enter',
                      onPressed: _connect,
                    ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ModernInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  const _ModernInput({required this.controller, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: BoxDecoration(
        color: BloomColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: BloomColors.textDark, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: BloomColors.textMuted),
          prefixIcon: Icon(icon, color: BloomColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  const _CodeBox({required this.ctrl, required this.focus, required this.onChanged});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        width: 44,
        height: 56,
        decoration: BoxDecoration(
          color: BloomColors.surface, 
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ctrl.text.isNotEmpty ? BloomColors.primary : Colors.transparent, width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: TextField(
          controller: ctrl,
          focusNode: focus,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: const TextStyle(color: BloomColors.textDark, fontSize: 22, fontWeight: FontWeight.w800),
          decoration: const InputDecoration(counterText:'', border: InputBorder.none),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
