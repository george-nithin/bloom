import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/wellness_profile.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';

/// Progressive, non-overwhelming personalization & insights section embedded
/// inside the Self Care Hub.
///
/// Surfaces at most ONE unanswered micro-question at a time, plays a brief
/// analyzing transition after saving, persists answers to [BloomState], and
/// renders tailored insights + an editable profile summary right inside Self Care.
class WellnessProfileSection extends StatefulWidget {
  final BloomState state;
  final void Function(SelfCareToolkitTarget target) onOpenTool;
  final Duration analyzingDuration;

  const WellnessProfileSection({
    super.key,
    required this.state,
    required this.onOpenTool,
    this.analyzingDuration = const Duration(milliseconds: 750),
  });

  @override
  State<WellnessProfileSection> createState() => _WellnessProfileSectionState();
}

class _WellnessProfileSectionState extends State<WellnessProfileSection>
    with SingleTickerProviderStateMixin {
  bool _isAnalyzing = false;
  String _analyzingLabel = 'Personalizing your Self Care...';
  Timer? _analyzeTimer;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _analyzeTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _openTopicQuestion(WellnessTopic topic) async {
    HapticFeedback.lightImpact();
    final existing = widget.state.wellnessProfile.selectedValuesForTopic(topic.id);

    final result = await showModalBottomSheet<_TopicSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WellnessQuestionSheet(
        topic: topic,
        initialSelections: existing,
      ),
    );

    if (!mounted || result == null) return;

    if (result.skipped) {
      await widget.state.skipWellnessTopic(topic.id);
      return;
    }

    if (result.selectedValues != null && result.selectedValues!.isNotEmpty) {
      await _saveWithAnalyzingFeedback(topic, result.selectedValues!);
    }
  }

  Future<void> _saveWithAnalyzingFeedback(
    WellnessTopic topic,
    List<String> values,
  ) async {
    setState(() {
      _isAnalyzing = true;
      _analyzingLabel = 'Personalizing insights for ${topic.shortLabel.toLowerCase()}...';
    });
    _pulseController.repeat(reverse: true);

    await widget.state.saveWellnessTopicAnswer(topic.id, values);

    _analyzeTimer?.cancel();
    _analyzeTimer = Timer(widget.analyzingDuration, () {
      if (!mounted) return;
      _pulseController.stop();
      setState(() {
        _isAnalyzing = false;
      });
    });
  }

  Future<void> _openProfileOverview() async {
    HapticFeedback.lightImpact();
    final visible = WellnessInsightEngine.visibleTopics(
      isPregnant: widget.state.isPregnant,
      tryingToConceive: widget.state.tryingToConceive,
    );

    final selectedTopic = await showModalBottomSheet<WellnessTopic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _WellnessProfileOverviewSheet(
        topics: visible,
        profile: widget.state.wellnessProfile,
      ),
    );

    if (!mounted || selectedTopic == null) return;
    await _openTopicQuestion(selectedTopic);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.state.wellnessProfile;
    final isPregnant = widget.state.isPregnant;
    final ttc = widget.state.tryingToConceive;

    final visibleTopics = WellnessInsightEngine.visibleTopics(
      isPregnant: isPregnant,
      tryingToConceive: ttc,
    );
    final answeredCount = WellnessInsightEngine.answeredCount(
      profile,
      isPregnant: isPregnant,
      tryingToConceive: ttc,
    );
    final nextTopic = WellnessInsightEngine.nextSuggestedTopic(
      profile,
      isPregnant: isPregnant,
      tryingToConceive: ttc,
    );
    final insights = WellnessInsightEngine.generateInsights(
      profile,
      isPregnant: isPregnant,
      tryingToConceive: ttc,
      age: widget.state.age,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Analyzing transition OR single progressive check-in card
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: _isAnalyzing
              ? _buildAnalyzingCard()
              : nextTopic != null
                  ? _buildProgressiveCheckInCard(
                      topic: nextTopic,
                      answeredCount: answeredCount,
                      totalCount: visibleTopics.length,
                    )
                  : const SizedBox.shrink(),
        ),

        // 2. Personalized Insights generated from saved answers
        if (!_isAnalyzing && insights.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildInsightsSection(insights),
        ],

        // 3. Saved Wellness Profile summary chips (editable anytime)
        if (!_isAnalyzing && answeredCount > 0) ...[
          const SizedBox(height: 12),
          _buildSavedProfileStrip(
            visibleTopics: visibleTopics,
            profile: profile,
            answeredCount: answeredCount,
          ),
        ],

        if (nextTopic != null || insights.isNotEmpty || _isAnalyzing)
          const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAnalyzingCard() {
    return Container(
      key: const ValueKey('wellness_analyzing_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF0F6), Color(0xFFFFF8FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = 0.94 + (_pulseController.value * 0.12);
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [BloomColors.primary, Color(0xFFE85D8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _analyzingLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tailoring your Self Care recommendations',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF7A6D68),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              minHeight: 5,
              backgroundColor: Color(0xFFFFDCEB),
              valueColor: AlwaysStoppedAnimation<Color>(BloomColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressiveCheckInCard({
    required WellnessTopic topic,
    required int answeredCount,
    required int totalCount,
  }) {
    return Container(
      key: ValueKey('progressive_prompt_${topic.id}'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF2F7), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: topic.accentColor.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: topic.accentColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: topic.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  topic.categoryTag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: topic.accentColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$answeredCount of $totalCount personalized',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8C7B75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      topic.accentColor,
                      topic.accentColor.withValues(alpha: 0.72),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(topic.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.question,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      topic.teaser,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7A6D68),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openTopicQuestion(topic),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [BloomColors.primary, Color(0xFFE85D8A)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.primary.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Answer (10 sec)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  widget.state.skipWellnessTopic(topic.id);
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF8C7B75),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                child: const Text(
                  'Skip for now',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsSection(List<WellnessInsight> insights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.insights_rounded,
              size: 18,
              color: BloomColors.primary,
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'Personalized For You',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _openProfileOverview,
              icon: const Icon(Icons.tune_rounded, size: 15),
              label: const Text('Your Profile'),
              style: TextButton.styleFrom(
                foregroundColor: BloomColors.primary,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: insights.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final insight = insights[index];
              return _buildInsightCard(insight);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard(WellnessInsight insight) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: insight.bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: insight.accentColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(insight.icon, size: 16, color: insight.accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  insight.badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: insight.accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            insight.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              insight.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B5E59),
                height: 1.32,
              ),
            ),
          ),
          if (insight.recommendedTool != null && insight.actionLabel != null)
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () => widget.onOpenTool(insight.recommendedTool!),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: insight.accentColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        insight.actionLabel!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: insight.accentColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: insight.accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSavedProfileStrip({
    required List<WellnessTopic> visibleTopics,
    required WellnessProfile profile,
    required int answeredCount,
  }) {
    final answeredTopics = visibleTopics
        .where((t) => profile.hasAnsweredTopic(t.id))
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E2E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: BloomColors.primary,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Your Saved Wellness Profile',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _openProfileOverview,
                child: Text(
                  '$answeredCount/${visibleTopics.length} topics',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: answeredTopics.map((topic) {
              final answers = profile.selectedValuesForTopic(topic.id);
              final summary = answers.length == 1
                  ? answers.first
                  : '${answers.first} +${answers.length - 1}';
              return GestureDetector(
                onTap: () => _openTopicQuestion(topic),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: topic.accentColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(topic.icon, size: 13, color: topic.accentColor),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '${topic.shortLabel}: $summary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _TopicSheetResult {
  final List<String>? selectedValues;
  final bool skipped;

  const _TopicSheetResult({this.selectedValues, this.skipped = false});
}

/// Clean single-topic question sheet inspired by Clover & Flo,
/// styled in Bloom's warm rose/blush design language.
class WellnessQuestionSheet extends StatefulWidget {
  final WellnessTopic topic;
  final List<String> initialSelections;

  const WellnessQuestionSheet({
    super.key,
    required this.topic,
    required this.initialSelections,
  });

  @override
  State<WellnessQuestionSheet> createState() => _WellnessQuestionSheetState();
}

class _WellnessQuestionSheetState extends State<WellnessQuestionSheet> {
  late final List<WellnessOption> _options;
  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _options = widget.topic.buildOptions();
    _selected = Set<String>.from(widget.initialSelections);
  }

  void _toggleOption(WellnessOption option) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!widget.topic.multiSelect) {
        _selected
          ..clear()
          ..add(option.value);
        return;
      }

      if (option.isSelectAll) {
        final nonExclusiveValues = _options
            .where((o) => !o.isExclusive)
            .map((o) => o.value)
            .toSet();
        if (_selected.contains(option.value)) {
          _selected.clear();
        } else {
          _selected
            ..clear()
            ..addAll(nonExclusiveValues);
        }
        return;
      }

      if (option.isExclusive) {
        if (_selected.contains(option.value)) {
          _selected.remove(option.value);
        } else {
          _selected
            ..clear()
            ..add(option.value);
        }
        return;
      }

      // Remove exclusive options and select-all marker when toggling a regular option
      for (final o in _options) {
        if (o.isExclusive || o.isSelectAll) {
          _selected.remove(o.value);
        }
      }

      if (_selected.contains(option.value)) {
        _selected.remove(option.value);
      } else {
        _selected.add(option.value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.86;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D8DC),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Top bar: Back + Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: BloomColors.textDark,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: widget.topic.accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          widget.topic.categoryTag,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: widget.topic.accentColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const _TopicSheetResult(skipped: true),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8C7B75),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Question title + optional guidance note
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    widget.topic.question,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      height: 1.28,
                    ),
                  ),
                  if (widget.topic.guidanceNote != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.topic.guidanceNote!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF7A6D68),
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (widget.topic.multiSelect) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Choose all that apply',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9C8B85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Stacked rounded option cards (Clover-inspired, Bloom palette)
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                itemCount: _options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final option = _options[index];
                  final isSelected = _selected.contains(option.value);

                  return GestureDetector(
                    onTap: () => _toggleOption(option),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFF0F6)
                            : const Color(0xFFF7F4F6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? BloomColors.primary
                              : Colors.transparent,
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  option.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                                if (option.subtitle != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    option.subtitle!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A6D68),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.check_circle_rounded,
                                color: BloomColors.primary,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.pop(
                            context,
                            _TopicSheetResult(
                              selectedValues: _selected.toList(),
                            ),
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    disabledBackgroundColor: const Color(0xFFF3C6DA),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save & Personalize',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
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

/// Overview sheet letting the user inspect, answer, or edit any single
/// wellness topic at their own pace.
class _WellnessProfileOverviewSheet extends StatelessWidget {
  final List<WellnessTopic> topics;
  final WellnessProfile profile;

  const _WellnessProfileOverviewSheet({
    required this.topics,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.8;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D8DC),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Wellness Profile',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tap any topic to answer or update at your own pace',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A6D68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: topics.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final topic = topics[index];
                  final answers = profile.selectedValuesForTopic(topic.id);
                  final answered = answers.isNotEmpty;

                  return GestureDetector(
                    onTap: () => Navigator.pop(context, topic),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: answered
                            ? const Color(0xFFFFF5F8)
                            : const Color(0xFFF9F7F8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: answered
                              ? topic.accentColor.withValues(alpha: 0.25)
                              : const Color(0xFFEEE5E9),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              topic.icon,
                              size: 20,
                              color: topic.accentColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topic.shortLabel,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  answered
                                      ? answers.join(', ')
                                      : 'Not answered yet — tap to personalize',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: answered
                                        ? const Color(0xFF5D4E4A)
                                        : const Color(0xFF9C8B85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            answered
                                ? Icons.edit_outlined
                                : Icons.add_circle_outline_rounded,
                            size: 18,
                            color: topic.accentColor,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
