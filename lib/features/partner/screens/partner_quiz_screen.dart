import'dart:async';
import '../../../theme/bloom_theme.dart';
import '../widgets/partner_ui_kit.dart';
import'package:flutter/material.dart';
import'package:google_fonts/google_fonts.dart';
import'../../../state/bloom_state.dart';
import'../../../models/partner_quiz_model.dart';
import'package:provider/provider.dart';
import'../../../state/partner_state.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// MAIN DAILY QUIZ SCREEN (Image 5)
/// ─────────────────────────────────────────────────────────────────────────────
class PartnerDailyQuizScreen extends StatefulWidget {

  const PartnerDailyQuizScreen({Key? key}) : super(key: key);

  @override
  State<PartnerDailyQuizScreen> createState() => _PartnerDailyQuizScreenState();
}

class _PartnerDailyQuizScreenState extends State<PartnerDailyQuizScreen> {
  late Timer _timer;
  Duration _timeLeft = const Duration(hours: 6, minutes: 14, seconds: 43);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          if (_timeLeft.inSeconds > 0) {
            _timeLeft = _timeLeft - const Duration(seconds: 1);
          } else {
            _timeLeft = const Duration(hours: 24);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDigit(int n) => n.toString().padLeft(2,'0');

  void _openQuestionModal(QuizQuestion question) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PartnerQuizQuestionScreen(
          question: question,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final activeQuiz = context.read<BloomState>().currentDailyQuiz;
    final answerObj = context.read<BloomState>().getQuizAnswer(activeQuiz.id);
    final partnerName = context.read<BloomState>().partnerNickname;
    final myName = context.read<BloomState>().name.isEmpty ?'You': context.read<BloomState>().name;
    final hasUserAnswered = answerObj?.userAnswer != null && answerObj!.userAnswer.isNotEmpty;
    final hasPartnerAnswered = answerObj?.partnerAnswer != null && answerObj!.partnerAnswer!.isNotEmpty;

    final hours = _formatDigit(_timeLeft.inHours);
    final mins = _formatDigit(_timeLeft.inMinutes.remainder(60));
    final secs = _formatDigit(_timeLeft.inSeconds.remainder(60));

    return Scaffold(
      backgroundColor: PartnerTheme.surfaceBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: BloomColors.textDark, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
'Daily Quiz',
          style: GoogleFonts.roboto(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: BloomColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ── Main Teaser Card ─────────────────────────────────────────────
            PartnerReveal(
              delayMs: 0,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: PartnerTheme.heroGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withValues(alpha: 0.24),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 86,
                      child: Image.asset(
'assets/images/woman_flat.webp',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Countdown timer box
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TimerBox(digit: hours[0]),
                      _TimerBox(digit: hours[1]),
                      _TimerSeparator(),
                      _TimerBox(digit: mins[0]),
                      _TimerBox(digit: mins[1]),
                      _TimerSeparator(),
                      _TimerBox(digit: secs[0]),
                      _TimerBox(digit: secs[1]),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Question title
                  Text(
                    activeQuiz.question,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // User & Partner Status Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // User Avatar & Label
                      Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFFF9388F),
                                child: Text(
                                  myName[0].toUpperCase(),
                                  style: GoogleFonts.roboto(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (hasUserAnswered)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check, size: 12, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hasUserAnswered ?'Done':'Your turn',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: hasUserAnswered ? const Color(0xFF34D399) : Colors.white70,
                            ),
                          ),
                        ],
                      ),

                      // Heart Connector Line
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Container(width: 16, height: 2, color: Colors.white24),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(Icons.favorite_rounded, color: Color(0xFFEC4899), size: 18),
                            ),
                            Container(width: 16, height: 2, color: Colors.white24),
                          ],
                        ),
                      ),

                      // Partner Avatar & Status Bubble
                      Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFFD946EF),
                                child: Text(
                                  partnerName[0].toUpperCase(),
                                  style: GoogleFonts.roboto(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (hasPartnerAnswered)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check, size: 12, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: hasPartnerAnswered
                                  ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              hasPartnerAnswered ?'Done':'Waiting for U',
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: hasPartnerAnswered ? const Color(0xFF34D399) : const Color(0xFFF472B6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Results View if both answered
                  if (answerObj != null && answerObj.isBothAnswered) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFEC4899).withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.stars_rounded, color: Color(0xFFFBBF24), size: 20),
                              const SizedBox(width: 6),
                              Text(
                                answerObj.isMatch ?'100% Match! Perfect Connection!':'Answers Shared!',
                                style: GoogleFonts.roboto(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFFBBF24),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('You said:', style: GoogleFonts.roboto(fontSize: 12, color: Colors.white60)),
                                    const SizedBox(height: 2),
                                    Text(answerObj.userAnswer, style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 32, color: Colors.white24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('$partnerName said:', style: GoogleFonts.roboto(fontSize: 12, color: Colors.white60)),
                                    const SizedBox(height: 2),
                                    Text(answerObj.partnerAnswer!, style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFFF472B6))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Big Purple Gradient Answer Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF9388F), Color(0xFFF0A898)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(27),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF9388F).withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () => _openQuestionModal(activeQuiz),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27),
                          ),
                        ),
                        child: Text(
                          hasUserAnswered ?'Change Answer':'Answer',
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),

            const SizedBox(height: 32),

            // ── ABOUT SECTION ────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PartnerGradientIcon(Icons.auto_awesome_rounded, size: 15),
                const SizedBox(width: 8),
                Text(
'ABOUT',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: BloomColors.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.diamond_outlined, color: Colors.white38, size: 14),
                const PartnerGradientIcon(Icons.auto_awesome_rounded, size: 15),
              ],
            ),
            const SizedBox(height: 16),

            // Goal Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: PartnerTheme.borderSoft),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PartnerIconBadge(
                        icon: Icons.favorite_rounded,
                        boxSize: 34,
                        iconSize: 17,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Goal',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Understand each other better and spark meaningful conversations through one fresh daily question.',
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: const Color(0xFF5D4F5A),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // How it works Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: PartnerTheme.borderSoft),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PartnerIconBadge(
                        icon: Icons.auto_awesome_rounded,
                        boxSize: 34,
                        iconSize: 17,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'How it works',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _BulletRow('One new randomized question unlocks every day'),
                  const SizedBox(height: 8),
                  const _BulletRow('Both partners answer independently and see where you align'),
                  const SizedBox(height: 8),
                  const _BulletRow('Daily reminders keep your streak and connection glowing'),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _TimerBox extends StatelessWidget {
  final String digit;
  const _TimerBox({required this.digit});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Text(
        digit,
        style: GoogleFonts.roboto(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _TimerSeparator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(':', style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white54)),
    );
  }
}

class _BulletRow extends StatelessWidget {
  final String text;
  const _BulletRow(this.text);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3, right: 8),
          child: PartnerGradientIcon(Icons.check_circle_rounded, size: 15),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: const Color(0xFF5D4F5A),
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// QUIZ QUESTION & SELECTION SCREEN (Image 1)
/// ─────────────────────────────────────────────────────────────────────────────
class PartnerQuizQuestionScreen extends StatefulWidget {
  final QuizQuestion question;

  const PartnerQuizQuestionScreen({
    Key? key,
    required this.question}) : super(key: key);

  @override
  State<PartnerQuizQuestionScreen> createState() => _PartnerQuizQuestionScreenState();
}

class _PartnerQuizQuestionScreenState extends State<PartnerQuizQuestionScreen> {
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    final existing = context.read<BloomState>().getQuizAnswer(widget.question.id);
    if (existing?.userAnswer != null && existing!.userAnswer.isNotEmpty) {
      _selectedOption = existing.userAnswer;
    }
  }

  void _submitAnswer() async {
    if (_selectedOption == null) return;
    await context.read<PartnerState>().submitPartnerQuizAnswer(widget.question.id, _selectedOption!);
    if (mounted) {
      Navigator.pop(context, _selectedOption);
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: const Color(0xFF161026),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
'Close',
              style: GoogleFonts.roboto(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: BoxDecoration(
              color: const Color(0xFF221838),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Progress Bar (Image 1)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    value: 0.75,
                    backgroundColor: Color(0xFF332650),
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA78BFA)),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 28),

                // Question Title
                Text(
                  widget.question.question,
                  style: GoogleFonts.roboto(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 32),

                // Radio Options List
                Expanded(
                  child: ListView.separated(
                    itemCount: widget.question.options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, idx) {
                      final option = widget.question.options[idx];
                      final isSelected = _selectedOption == option;

                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedOption = option);
                          _submitAnswer();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF3B285D)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFA78BFA)
                                  : Colors.white.withValues(alpha: 0.1),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: GoogleFonts.roboto(
                                    fontSize: 17,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              // Radio Circle
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFA78BFA)
                                        : Colors.white38,
                                    width: isSelected ? 6 : 2,
                                  ),
                                  color: isSelected ? Colors.white : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _selectedOption != null ? _submitAnswer : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF9388F),
                      disabledBackgroundColor: Colors.white12,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Text(
'Confirm Answer',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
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
      ),
    );
  }
}
