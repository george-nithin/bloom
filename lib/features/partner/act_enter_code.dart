import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';

/// Screen for entering a code received from a partner
class EnterCodeScreen extends StatefulWidget {
  final BloomState state;
  const EnterCodeScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _nameCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  String get _code =>
      _controllers.map((c) => c.text.toUpperCase()).join();

  bool get _isCodeFull => _code.length == 6 && !_code.contains(' ');

  Future<void> _connect() async {
    if (!_isCodeFull) {
      setState(() => _error = 'Please enter all 6 characters of the code.');
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = "Please enter your partner's name.");
      return;
    }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 1200));
    try {
      final success = await widget.state.enterPartnerCode(_code, _nameCtrl.text.trim());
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
        _error = e.toString().replaceAll('Exception: ', '');
      });
      return;
    }
    
    // Show connected confirmation
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => _PartnerConnectedScreen(
        state: widget.state,
        partnerName: _nameCtrl.text.trim(),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0ECFF),
      body: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _Blob(size: 200)),

          SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text("Enter partner's code",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        const Text('💞', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 20),
                        Text(
                          'Connect with your partner',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: const Color(0xFF2D1B14)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Enter the 6-character code your partner shared with you",
                          style: TextStyle(fontSize: 14, color: const Color(0xFFA89B94), height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // Code input boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (i) {
                            return Container(
                              width: 48,
                              height: 56,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _controllers[i].text.isNotEmpty
                                      ? const Color(0xFFD97FB0)
                                      : const Color(0xFFE0D8F0),
                                  width: 1.5,
                                ),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
                              ),
                              child: TextField(
                                controller: _controllers[i],
                                focusNode: _focusNodes[i],
                                textAlign: TextAlign.center,
                                textCapitalization: TextCapitalization.characters,
                                maxLength: 1,
                                style: TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF2D1B14)),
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: "Partner's name",
                              labelStyle: TextStyle(color: const Color(0xFFA89B94)),
                              prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFFD97FB0)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.transparent,
                            ),
                            style: TextStyle(color: const Color(0xFF2D1B14)),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),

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
                                Expanded(child: Text(_error!, style: TextStyle(fontSize: 13, color: const Color(0xFFD94F4F)))),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        GestureDetector(
                          onTap: (_isCodeFull && !_loading) ? _connect : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: _isCodeFull
                                  ? const LinearGradient(colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)])
                                  : LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade300]),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: _isCodeFull
                                  ? [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))]
                                  : [],
                            ),
                            alignment: Alignment.center,
                            child: _loading
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                : Text('Connect with partner',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: _isCodeFull ? Colors.white : const Color(0xFFA89B94))),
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
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Partner connected confirmation
// ─────────────────────────────────────────────────────────────────────────────
class _PartnerConnectedScreen extends StatelessWidget {
  final BloomState state;
  final String partnerName;
  const _PartnerConnectedScreen({required this.state, required this.partnerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD6DF), Color(0xFFFFF5F8), Colors.white],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const Text('🎉', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              Text("You're connected!",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: const Color(0xFF2D1B14))),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "You and $partnerName are now connected on Bloom. You'll both stay in sync, together. 💕",
                  style: TextStyle(fontSize: 16, color: const Color(0xFF6B5B5B), height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6))],
                    ),
                    alignment: Alignment.center,
                    child: Text("Let's go! 💞",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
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

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, this.opacity = 0.5});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFFFF9BAB), const Color(0xFFFF9BAB).withOpacity(0)]),
        ),
      ),
    );
  }
}
