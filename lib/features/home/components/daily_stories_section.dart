import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/daily_story.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';
import '../../cycle/act_period_symptom_log.dart';
import '../../cycle/act_story_viewer.dart';

/// Reusable horizontal Daily Stories strip (shared from Calendar to Homescreen).
/// Fetches phase-appropriate stories from Supabase `daily_stories` and includes
/// the quick "Add how you feel today" check-in card.
class DailyStoriesSection extends StatefulWidget {
  final EdgeInsetsGeometry padding;

  const DailyStoriesSection({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  @override
  State<DailyStoriesSection> createState() => _DailyStoriesSectionState();
}

class _DailyStoriesSectionState extends State<DailyStoriesSection> {
  List<DailyStory> _dailyStories = [];
  bool _isLoadingStories = true;

  @override
  void initState() {
    super.initState();
    _fetchStories();
  }

  Future<void> _fetchStories() async {
    try {
      final response = await Supabase.instance.client
          .from('daily_stories')
          .select()
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _dailyStories = (response as List)
              .map((json) => DailyStory.fromJson(json))
              .toList();
          _isLoadingStories = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching daily stories: $e');
      if (mounted) {
        setState(() {
          _isLoadingStories = false;
        });
      }
    }
  }

  List<DailyStory> _getFilteredStories(BloomState state) {
    if (state.isPregnant) {
      return _dailyStories
          .where(
            (s) =>
                s.phases.map((p) => p.toLowerCase()).contains('pregnancy') ||
                s.phases.isEmpty,
          )
          .toList();
    }

    final currentPhaseRaw = state.cycInfo().phase.toLowerCase();
    String normalizedPhase = 'follicular';
    if (currentPhaseRaw.contains('period')) normalizedPhase = 'menstruation';
    if (currentPhaseRaw.contains('follicular') ||
        currentPhaseRaw.contains('building up')) {
      normalizedPhase = 'follicular';
    }
    if (currentPhaseRaw.contains('ovulation')) normalizedPhase = 'ovulation';
    if (currentPhaseRaw.contains('luteal')) normalizedPhase = 'luteal';

    return _dailyStories.where((s) {
      if (s.phases.isEmpty) return true;
      final loweredPhases = s.phases.map((p) => p.toLowerCase()).toList();
      return loweredPhases.contains(normalizedPhase);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final stories = _getFilteredStories(state);

    return Column(
      key: const ValueKey('home_daily_stories_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.padding,
          child: Text(
            'Daily Stories',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 142,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: widget.padding,
            children: [
              // 1. Add how you feel today quick card
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PeriodSymptomLogScreen(
                        date: DateTime.now(),
                      ),
                    ),
                  ).then((_) {
                    if (mounted) setState(() {});
                  });
                },
                child: Container(
                  width: 112,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF1F6), Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: BloomColors.primary.withValues(alpha: 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.primary.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [BloomColors.primary, Color(0xFFE85D8A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(
                          Icons.add_reaction_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Add how you\nfeel today',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Dynamic Stories
              if (_isLoadingStories)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: BloomColors.primary,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                )
              else
                ...stories.map((story) {
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryViewerScreen(story: story),
                        ),
                      );
                    },
                    child: Container(
                      width: 112,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: BloomColors.primary.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        image: story.coverImageUrl != null
                            ? DecorationImage(
                                image: CachedNetworkImageProvider(
                                  story.coverImageUrl!,
                                ),
                                fit: BoxFit.cover,
                              )
                            : null,
                        gradient: story.coverImageUrl == null
                            ? const LinearGradient(
                                colors: [
                                  BloomColors.primary,
                                  BloomColors.gradientBottom,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.black.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if ((story.category ?? '').isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  story.category!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.roboto(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                            Text(
                              story.title,
                              style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
