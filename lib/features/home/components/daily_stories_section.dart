import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../models/daily_story.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';
import '../../cycle/act_period_symptom_log.dart';
import '../../cycle/act_story_viewer.dart';
import '../../stories/repositories/story_repository.dart';
import '../../stories/widgets/story_thumbnail.dart';

/// Reusable horizontal Daily Stories strip (shared from Calendar to Homescreen).
/// Fetches phase-appropriate stories via [StoryRepository] (supporting both
/// v2 native stories and v1 legacy stories) and includes the quick
/// "Add how you feel today" check-in card.
class DailyStoriesSection extends StatefulWidget {
  final EdgeInsetsGeometry padding;
  final StoryRepository? repository;

  const DailyStoriesSection({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.repository,
  });

  @override
  State<DailyStoriesSection> createState() => _DailyStoriesSectionState();
}

class _DailyStoriesSectionState extends State<DailyStoriesSection> {
  late final StoryRepository _repository;
  List<DailyStory> _dailyStories = [];
  Set<String> _viewedStoryIds = {};
  bool _isLoadingStories = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StoryRepository.instance;
    _fetchStories();
  }

  Future<void> _fetchStories() async {
    try {
      final results = await Future.wait([
        _repository.fetchPublishedStories(limit: 30, offset: 0),
        _repository.getViewedStoryIds(),
      ]);

      if (mounted) {
        final stories = results[0] as List<DailyStory>;
        setState(() {
          _dailyStories = stories;
          _viewedStoryIds = Set<String>.from(results[1] as Set<String>);
          _isLoadingStories = false;
        });
        for (final s in stories.take(6)) {
          _repository.prefetchNextStorySlides(s);
        }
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
    return StoryRepository.filterStoriesForReproductiveState(
      stories: _dailyStories,
      isPregnant: state.isPregnant,
      currentPhaseRaw: state.cycInfo().phase,
      isPostpartum: state.isPostpartum,
      tryingToConceive: state.tryingToConceive,
    );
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

              // 2. Dynamic Stories (v2 native + v1 legacy compatible)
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
                ...stories.asMap().entries.map((entry) {
                  final index = entry.key;
                  final story = entry.value;
                  return StoryThumbnail(
                    key: ValueKey('story_thumb_${story.id}'),
                    story: story,
                    isViewed: _viewedStoryIds.contains(story.id),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryViewerScreen(
                            story: story,
                            stories: stories,
                            initialStoryIndex: index,
                            repository: _repository,
                            onStoryViewed: (viewedId) {
                              if (mounted &&
                                  !_viewedStoryIds.contains(viewedId)) {
                                setState(() {
                                  _viewedStoryIds.add(viewedId);
                                });
                              }
                            },
                          ),
                        ),
                      );
                    },
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
