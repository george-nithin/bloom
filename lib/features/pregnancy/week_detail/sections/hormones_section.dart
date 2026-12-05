import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../helpers/emoji_utils.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class HormonesSection extends StatefulWidget {
  final String text;
  const HormonesSection({Key? key, required this.text}) : super(key: key);

  @override
  State<HormonesSection> createState() => _HormonesSectionState();
}

class _HormonesSectionState extends State<HormonesSection> {
  late PageController _pageController;
  int _currentIndex = 0;
  late List<String> _points;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.35);
    _points = _splitSentences(widget.text);
    if (_points.isEmpty) {
      _points = ["No details available."];
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> _splitSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Widget _buildIconBubble(int index) {
    final icon = EmojiUtils.hormone(index);
    final tileColor = palette[index % palette.length];

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [tileColor.withValues(alpha: 0.55), tileColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: tileColor.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white, size: 36),
    );
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF6BBFB5);

    return SectionCard(
      title: 'Hormones',
      color: color,
      icon: Icons.biotech_rounded,
      pattern: PatternType.molecule,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemCount: _points.length,
              itemBuilder: (context, index) {
                return Center(
                  child: Transform.scale(
                    scale: index == _currentIndex ? 1.0 : 0.6,
                    child: _buildIconBubble(index),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Details for the currently selected item
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey<int>(_currentIndex),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                _points[_currentIndex],
                style: AppTextStyles.sf(
                  fontSize: 14,
                  color: BloomColors.textDark,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
