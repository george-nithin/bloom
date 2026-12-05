import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/wellness_profile.dart';
import '../../../state/bloom_state.dart';
import 'sc_ui.dart';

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
    final existing = widget.state.wellnessProfile.selectedValuesForTopic(
      topic.id,
    );

    final result = await showModalBottomSheet<_TopicSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          WellnessQuestionSheet(topic: topic, initialSelections: existing),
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
      _analyzingLabel =
          'Personalizing insights for ${topic.shortLabel.toLowerCase()}...';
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

        // 2. Personalized insights generated from saved answers
        if (!_isAnalyzing && insights.isNotEmpty) ...[
          const SizedBox(height: 20),
          _buildInsightsSection(insights),
        ],

        // 3. Saved wellness profile summary (editable anytime)
        if (!_isAnalyzing && answeredCount > 0) ...[
          const SizedBox(height: 16),
          _buildSavedProfileStrip(
            visibleTopics: visibleTopics,
            profile: profile,
            answeredCount: answeredCount,
          ),
        ],

        if (nextTopic != null || insights.isNotEmpty || _isAnalyzing)
          const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildAnalyzingCard() {
    return ScCard(
      key: const ValueKey('wellness_analyzing_card'),
      surface: ScSurface.blush,
      radius: ScRadius.leaf,
      padding: const EdgeInsets.all(22),
      watermark: Icons.auto_awesome_rounded,
      watermarkAlignment: Alignment.topRight,
      watermarkShift: const Offset(26, -26),
      watermarkSize: 130,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = 0.94 + (_pulseController.value * 0.12);
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ScGradients.rose,
                boxShadow: [
                  BoxShadow(
                    color: ScColors.rose.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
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
            style: scText(15, weight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Tailoring your Self Care recommendations',
            textAlign: TextAlign.center,
            style: scText(12, weight: FontWeight.w500, color: ScColors.inkSoft),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              minHeight: 5,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(ScColors.rose),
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
    return ScCard(
      key: ValueKey('progressive_prompt_${topic.id}'),
      surface: ScSurface.white,
      radius: ScRadius.leaf,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      watermark: topic.icon,
      watermarkAlignment: Alignment.topRight,
      watermarkShift: const Offset(34, -34),
      watermarkSize: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: ScPill(
                  label: topic.categoryTag,
                  icon: Icons.favorite_rounded,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$answeredCount of $totalCount personalized',
                    style: scText(
                      10.5,
                      weight: FontWeight.w600,
                      color: ScColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 104,
                    child: Row(
                      children: List.generate(totalCount, (i) {
                        return Expanded(
                          child: Container(
                            height: 4,
                            margin: EdgeInsets.only(
                              right: i == totalCount - 1 ? 0 : 3,
                            ),
                            decoration: BoxDecoration(
                              color: i < answeredCount
                                  ? ScColors.rose
                                  : ScColors.blush,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScIconBadge(
                icon: topic.icon,
                size: 54,
                iconSize: 26,
                foreground: Colors.white,
                gradient: ScGradients.rose,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.question,
                      style: scText(
                        16.5,
                        weight: FontWeight.w800,
                        height: 1.28,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      topic.teaser,
                      style: scText(
                        12.5,
                        weight: FontWeight.w500,
                        color: ScColors.inkSoft,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openTopicQuestion(topic),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 13,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: ScGradients.rose,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: ScColors.rose.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 17,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            'Answer in 10 sec',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: scText(
                              13,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  widget.state.skipWellnessTopic(topic.id);
                },
                style: TextButton.styleFrom(
                  foregroundColor: ScColors.inkSoft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                child: Text(
                  'Skip for now',
                  style: scText(
                    12,
                    weight: FontWeight.w600,
                    color: ScColors.inkSoft,
                  ),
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
        ScSectionHeader(
          icon: Icons.auto_awesome_rounded,
          title: 'Personalized for you',
          actionLabel: 'Your profile',
          onAction: _openProfileOverview,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            itemCount: insights.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) =>
                _buildInsightCard(insights[index], index),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard(WellnessInsight insight, int index) {
    final surface = ScSurface.at(index);
    final radius = index.isEven ? ScRadius.leaf : ScRadius.leafAlt;
    final hasAction =
        insight.recommendedTool != null && insight.actionLabel != null;

    return ScCard(
      surface: surface,
      radius: radius,
      width: 276,
      padding: const EdgeInsets.all(16),
      watermark: insight.icon,
      watermarkSize: 108,
      watermarkShift: const Offset(26, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScIconBadge(
                icon: insight.icon,
                size: 34,
                background: surface.chipBg,
                foreground: surface.chipFg,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  insight.badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: scText(
                    11.5,
                    weight: FontWeight.w700,
                    color: surface.sub,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            insight.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: scText(15, weight: FontWeight.w800, color: surface.fg),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              insight.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: scText(
                12,
                weight: FontWeight.w500,
                color: surface.sub,
                height: 1.38,
              ),
            ),
          ),
          if (hasAction)
            GestureDetector(
              onTap: () => widget.onOpenTool(insight.recommendedTool!),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: surface.chipBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      insight.actionLabel!,
                      style: scText(
                        11.5,
                        weight: FontWeight.w700,
                        color: surface.chipFg,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: surface.chipFg,
                    ),
                  ],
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

    return ScCard(
      surface: ScSurface.white,
      radius: ScRadius.softAlt,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ScIconBadge(
                icon: Icons.person_rounded,
                size: 30,
                iconSize: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your wellness profile',
                  style: scText(14, weight: FontWeight.w800),
                ),
              ),
              GestureDetector(
                onTap: _openProfileOverview,
                child: ScPill(
                  label: '$answeredCount/${visibleTopics.length} topics',
                  icon: Icons.tune_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(answeredTopics.length, (i) {
              final topic = answeredTopics[i];
              final tone = ScTone.at(i);
              final answers = profile.selectedValuesForTopic(topic.id);
              final summary = answers.length == 1
                  ? answers.first
                  : '${answers.first} +${answers.length - 1}';
              return GestureDetector(
                onTap: () => _openTopicQuestion(topic),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: tone.bg,
                    borderRadius: i.isEven ? ScRadius.tileA : ScRadius.tileB,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(topic.icon, size: 14, color: tone.fg),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${topic.shortLabel}: $summary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: scText(11, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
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

/// Single-topic question sheet in Bloom's rose/blush language.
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
    final maxHeight = MediaQuery.of(context).size.height * 0.88;
    final multi = widget.topic.multiSelect;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: ScColors.mist,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                color: ScColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: ScColors.ink),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const _TopicSheetResult(skipped: true),
                    ),
                    child: Text(
                      'Skip',
                      style: scText(
                        14,
                        weight: FontWeight.w700,
                        color: ScColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  ScIconBadge(
                    icon: widget.topic.icon,
                    size: 60,
                    iconSize: 28,
                    foreground: Colors.white,
                    gradient: ScGradients.rose,
                  ),
                  const SizedBox(height: 12),
                  ScPill(label: widget.topic.categoryTag),
                  const SizedBox(height: 12),
                  Text(
                    widget.topic.question,
                    textAlign: TextAlign.center,
                    style: scText(21, weight: FontWeight.w800, height: 1.25),
                  ),
                  if (widget.topic.guidanceNote != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.topic.guidanceNote!,
                      textAlign: TextAlign.center,
                      style: scText(
                        12.5,
                        weight: FontWeight.w500,
                        color: ScColors.inkSoft,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (multi) ...[
                    const SizedBox(height: 10),
                    const ScPill(
                      label: 'Choose all that apply',
                      icon: Icons.checklist_rounded,
                      background: Colors.white,
                      foreground: ScColors.inkSoft,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Option cards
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
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? ScColors.petal : Colors.white,
                        borderRadius: index.isEven
                            ? ScRadius.tileA
                            : ScRadius.tileB,
                        border: Border.all(
                          color: isSelected ? ScColors.rose : ScColors.line,
                          width: isSelected ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.label,
                                  style: scText(
                                    14.5,
                                    weight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                                if (option.subtitle != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    option.subtitle!,
                                    style: scText(
                                      11.5,
                                      weight: FontWeight.w500,
                                      color: ScColors.inkSoft,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: multi
                                  ? BoxShape.rectangle
                                  : BoxShape.circle,
                              borderRadius: multi
                                  ? BorderRadius.circular(8)
                                  : null,
                              color: isSelected
                                  ? ScColors.rose
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? ScColors.rose
                                    : ScColors.rose.withValues(alpha: 0.35),
                                width: 1.6,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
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
                child: ElevatedButton.icon(
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.pop(
                          context,
                          _TopicSheetResult(selectedValues: _selected.toList()),
                        ),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(
                    'Save & personalize',
                    style: scText(
                      15,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ScColors.rose,
                    disabledBackgroundColor: const Color(0xFFF7C5D9),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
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
    final maxHeight = MediaQuery.of(context).size.height * 0.82;
    final answeredCount = topics
        .where((t) => profile.selectedValuesForTopic(t.id).isNotEmpty)
        .length;
    final ratio = topics.isEmpty ? 0.0 : answeredCount / topics.length;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: ScColors.mist,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                color: ScColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your wellness profile',
                          style: scText(20, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tap any topic to answer or update it',
                          style: scText(
                            12,
                            weight: FontWeight.w500,
                            color: ScColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: ScColors.ink),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: ScColors.blush,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ScColors.rose,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$answeredCount/${topics.length}',
                    style: scText(
                      12,
                      weight: FontWeight.w700,
                      color: ScColors.rose,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                itemCount: topics.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final topic = topics[index];
                  final answers = profile.selectedValuesForTopic(topic.id);
                  final answered = answers.isNotEmpty;
                  final tone = ScTone.at(index);

                  return GestureDetector(
                    onTap: () => Navigator.pop(context, topic),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: answered ? ScColors.petal : Colors.white,
                        borderRadius: index.isEven
                            ? ScRadius.tileA
                            : ScRadius.tileB,
                        border: Border.all(
                          color: answered
                              ? ScColors.rose.withValues(alpha: 0.3)
                              : ScColors.line,
                        ),
                      ),
                      child: Row(
                        children: [
                          ScIconBadge(
                            icon: topic.icon,
                            size: 44,
                            background: tone.bg,
                            foreground: tone.fg,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topic.shortLabel,
                                  style: scText(14, weight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  answered
                                      ? answers.join(', ')
                                      : 'Not answered yet. Tap to personalize.',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: scText(
                                    12,
                                    weight: FontWeight.w500,
                                    color: answered
                                        ? ScColors.ink
                                        : ScColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            answered
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            size: 22,
                            color: answered
                                ? ScColors.rose
                                : ScColors.rose.withValues(alpha: 0.55),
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
