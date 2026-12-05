import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

/// Color themes for the atmospheric gradient-to-white chat reveal experience.
class BloomGuidanceTheme {
  final Color topColor;
  final Color midColor;
  final Color softColor;
  final Color accentColor;

  const BloomGuidanceTheme({
    required this.topColor,
    required this.midColor,
    required this.softColor,
    required this.accentColor,
  });

  static const mentalHealth = BloomGuidanceTheme(
    topColor: BloomColors.primary,
    midColor: Color(0xFFFF88AD),
    softColor: Color(0xFFFFE9F0),
    accentColor: BloomColors.primary,
  );

  static const partnerTips = BloomGuidanceTheme(
    topColor: Color(0xFFE65C7B),
    midColor: Color(0xFFF5A393),
    softColor: Color(0xFFFFF0EA),
    accentColor: Color(0xFFE06256),
  );

  static const lifestyle = BloomGuidanceTheme(
    topColor: Color(0xFF9B6BC9),
    midColor: Color(0xFFE394B8),
    softColor: Color(0xFFF9ECF4),
    accentColor: Color(0xFF8C5CF2),
  );

  static const specialConditions = BloomGuidanceTheme(
    topColor: Color(0xFFE07A5F),
    midColor: Color(0xFFF5A98E),
    softColor: Color(0xFFFFF2EC),
    accentColor: Color(0xFFD96548),
  );
}

/// Parses raw guidance text into clean chat-ready tip bubbles (strips bullets).
List<String> parseGuidanceMessages(String raw) {
  final bulletPrefix = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—·●○■□]+');
  final lines = raw
      .split(RegExp(r'\n+|(?<=[.!?])\s+'))
      .map((s) => s.replaceFirst(bulletPrefix, '').trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (lines.isEmpty) {
    final cleaned = raw.replaceFirst(bulletPrefix, '').trim();
    return cleaned.isEmpty ? [] : [cleaned];
  }
  return lines;
}

/// Launches the full-screen atmospheric gradient-to-white chat reveal page.
Future<void> openBloomGuidanceChat(
  BuildContext context, {
  required String title,
  required String headerTag,
  required String subtitle,
  required IconData icon,
  required List<String> messages,
  required BloomGuidanceTheme theme,
  String? bottomActionLabel,
  VoidCallback? onBottomAction,
}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => BloomGuidanceChatScreen(
        title: title,
        headerTag: headerTag,
        subtitle: subtitle,
        icon: icon,
        messages: messages,
        theme: theme,
        bottomActionLabel: bottomActionLabel,
        onBottomAction: onBottomAction,
      ),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    ),
  );
}

/// Compact clickable icon + text card placed inside Mom / Wellness tabs.
/// Uses the reference's airy Bloom gradient-fading-into-white look.
class BloomGuidanceChatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final int messageCount;
  final BloomGuidanceTheme theme;
  final VoidCallback onTap;

  const BloomGuidanceChatCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.messageCount,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              theme.softColor,
              Colors.white,
              Colors.white,
            ],
            stops: const [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(
            color: theme.accentColor.withValues(alpha: 0.16),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.accentColor.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [theme.topColor, theme.midColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: theme.topColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 12.8,
                      color: BloomColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: theme.accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$messageCount ${messageCount == 1 ? 'note' : 'notes'} · Tap to open',
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: theme.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: theme.softColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: theme.accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact 2×2 grid tile for launching an atmospheric Bloom guidance chat page.
class BloomGuidanceGridTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final int messageCount;
  final BloomGuidanceTheme theme;
  final VoidCallback onTap;

  const BloomGuidanceGridTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.messageCount,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              theme.softColor,
              Colors.white,
              Colors.white,
            ],
            stops: const [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(
            color: theme.accentColor.withValues(alpha: 0.16),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.accentColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [theme.topColor, theme.midColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: theme.topColor.withValues(alpha: 0.24),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme.softColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: theme.accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.roboto(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: BloomColors.textMuted,
                height: 1.35,
              ),
            ),
            const Spacer(),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$messageCount ${messageCount == 1 ? 'note' : 'notes'}',
                style: GoogleFonts.roboto(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: theme.accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen atmospheric page matching the reference's top-gradient-into-white
/// canvas, revealing guidance details one after another like chat messages.
class BloomGuidanceChatScreen extends StatefulWidget {
  final String title;
  final String headerTag;
  final String subtitle;
  final IconData icon;
  final List<String> messages;
  final BloomGuidanceTheme theme;
  final String? bottomActionLabel;
  final VoidCallback? onBottomAction;

  const BloomGuidanceChatScreen({
    super.key,
    required this.title,
    required this.headerTag,
    required this.subtitle,
    required this.icon,
    required this.messages,
    required this.theme,
    this.bottomActionLabel,
    this.onBottomAction,
  });

  @override
  State<BloomGuidanceChatScreen> createState() =>
      _BloomGuidanceChatScreenState();
}

class _BloomGuidanceChatScreenState extends State<BloomGuidanceChatScreen> {
  final ScrollController _scrollController = ScrollController();
  int _visibleCount = 0;
  Timer? _revealTimer;

  bool get _allRevealed => _visibleCount >= widget.messages.length;

  @override
  void initState() {
    super.initState();
    if (widget.messages.isNotEmpty) {
      // Reveal first message immediately so the screen feels alive right away
      _visibleCount = 1;
      if (widget.messages.length > 1) {
        _scheduleNext();
      }
    }
  }

  void _scheduleNext() {
    _revealTimer?.cancel();
    _revealTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _visibleCount = (_visibleCount + 1).clamp(0, widget.messages.length);
      });
      _scrollToBottom();
      if (!_allRevealed) {
        _scheduleNext();
      }
    });
  }

  void _revealAllNow() {
    _revealTimer?.cancel();
    setState(() => _visibleCount = widget.messages.length);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;

    return Scaffold(
      key: const ValueKey('bloom_guidance_chat_screen'),
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              t.topColor,
              t.midColor,
              t.softColor,
              Colors.white,
              Colors.white,
            ],
            stops: const [0.0, 0.22, 0.42, 0.58, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Top Bar (reference: soft white label left + frosted X right) ─
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 18, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.headerTag,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.3,
                        ),
                      ),
                    ),
                    GestureDetector(
                      key: const ValueKey('guidance_chat_close'),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Scrollable Editorial Intro + Sequential Chat Messages ──────
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
                  children: [
                    // Editorial icon + bold title + subtitle (matching reference)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: t.topColor.withValues(alpha: 0.2),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(widget.icon, color: t.accentColor, size: 22),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.title,
                      style: GoogleFonts.roboto(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                        letterSpacing: -0.6,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.subtitle,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: BloomColors.textMuted,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Sequential chat bubbles
                    ...List.generate(_visibleCount, (index) {
                      return _AnimatedChatBubble(
                        key: ValueKey('chat_bubble_$index'),
                        text: widget.messages[index],
                        index: index,
                        theme: t,
                      );
                    }),

                    // Typing indicator while more messages are arriving
                    if (!_allRevealed)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: t.softColor.withValues(alpha: 0.7),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(18),
                                  topRight: Radius.circular(18),
                                  bottomRight: Radius.circular(18),
                                  bottomLeft: Radius.circular(6),
                                ),
                              ),
                              child: _TypingDots(color: t.accentColor),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // ── Bottom Bar (Show All / Optional Action / Done) ─────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                child: Row(
                  children: [
                    if (!_allRevealed)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _revealAllNow,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: t.accentColor,
                            side: BorderSide(
                              color: t.accentColor.withValues(alpha: 0.35),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            'Show all (${widget.messages.length})',
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      if (widget.bottomActionLabel != null &&
                          widget.onBottomAction != null) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onBottomAction,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: t.accentColor,
                              side: BorderSide(
                                color: t.accentColor.withValues(alpha: 0.35),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: Text(
                              widget.bottomActionLabel!,
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: t.accentColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            'Done',
                            style: GoogleFonts.roboto(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedChatBubble extends StatelessWidget {
  final String text;
  final int index;
  final BloomGuidanceTheme theme;

  const _AnimatedChatBubble({
    super.key,
    required this.text,
    required this.index,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: theme.softColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${index + 1}',
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: theme.accentColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                    bottomLeft: Radius.circular(6),
                  ),
                  border: Border.all(
                    color: theme.accentColor.withValues(alpha: 0.14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  text,
                  style: AppTextStyles.sf(
                    fontSize: 14.5,
                    height: 1.55,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  final Color color;
  const _TypingDots({required this.color});

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = ((_ctrl.value * 3) - i).clamp(0.0, 1.0);
            final alpha = 0.3 + 0.7 * (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: alpha),
              ),
            );
          }),
        );
      },
    );
  }
}
