import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';
import '../../../state/partner_state.dart';

class PartnerNicknameScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const PartnerNicknameScreen({
    Key? key,
    this.onCompleted}) : super(key: key);

  @override
  State<PartnerNicknameScreen> createState() => _PartnerNicknameScreenState();
}

class _PartnerNicknameScreenState extends State<PartnerNicknameScreen> {
  late final TextEditingController _controller;
  static const int _maxLen = 20;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final initialName = context.read<BloomState>().partnerNickname;
    _controller = TextEditingController(text: initialName == 'Partner' ? 'Babe' : initialName);
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      await context.read<PartnerState>().updatePartnerNickname(text);
      if (mounted) {
        if (widget.onCompleted != null) {
          widget.onCompleted!();
        } else {
          Navigator.pop(context, text);
        }
      }
    } catch (e) {
      debugPrint('Error saving nickname: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final textLen = _controller.text.length;
    final isValid = textLen > 0 && textLen <= _maxLen;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4F7), // Soft pink background matching screenshot
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E1B2E), size: 24),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Title
              Text(
                'Set a sweet nickname\nfor your partner',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E1B2E),
                  height: 1.25,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 48),

              // Text Field Card Container
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        maxLength: _maxLen,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E1B2E),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Babe',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFD1D5DB),
                          ),
                          border: InputBorder.none,
                          counterText: '', // Hide standard bottom counter
                        ),
                        onSubmitted: (_) {
                          if (isValid) _handleSave();
                        },
                      ),
                    ),
                    Text(
                      '$textLen/$_maxLen',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textLen > _maxLen ? const Color(0xFFEF4444) : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Next Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isValid && !_isSaving ? _handleSave : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFC5C82), // Primary pink from screenshot
                    disabledBackgroundColor: const Color(0xFFFCA5A5).withValues(alpha: 0.5),
                    elevation: 4,
                    shadowColor: const Color(0xFFFC5C82).withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          'Next',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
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
