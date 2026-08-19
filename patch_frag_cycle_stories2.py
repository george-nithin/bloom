import sys

file_path = 'lib/features/cycle/frag_cycle.dart'

with open(file_path, 'r') as f:
    content = f.read()

# 1. Add Imports
if "import '../../models/daily_story.dart';" not in content:
    content = content.replace("import '../../models/cycle.dart';", "import '../../models/cycle.dart';\nimport '../../models/daily_story.dart';\nimport 'act_story_viewer.dart';\nimport 'package:supabase_flutter/supabase_flutter.dart';\nimport 'package:cached_network_image/cached_network_image.dart';")

# 2. Add State variables
if "_dailyStories" not in content:
    state_vars = """  bool _periodPromptDismissedToday = false;
  String _todayKey = '';
  late CycleRepository _cycleRepository;
  List<DailyStory> _dailyStories = [];
  bool _isLoadingStories = true;
"""
    content = content.replace("  bool _periodPromptDismissedToday = false;\n  String _todayKey = '';\n  late CycleRepository _cycleRepository;", state_vars)

# 3. Add fetch logic in initState
if "_fetchStories()" not in content:
    init_state = """    _loadPromptDismissState();
    _fetchStories();
"""
    content = content.replace("    _loadPromptDismissState();", init_state)

# 4. Add _fetchStories function
fetch_func = """
  Future<void> _fetchStories() async {
    try {
      final response = await Supabase.instance.client
          .from('daily_stories')
          .select()
          .order('created_at', ascending: false);
      
      if (mounted) {
        setState(() {
          _dailyStories = (response as List).map((json) => DailyStory.fromJson(json)).toList();
          _isLoadingStories = false;
        });
      }
    } catch (e) {
      print("Error fetching stories: $e");
      if (mounted) {
        setState(() {
          _isLoadingStories = false;
        });
      }
    }
  }
"""

widget_code = """
  Widget _buildDailyStoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            "Daily Stories",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
              fontFamily: 'Outfit',
            ),
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              // 1. Add how you feel today
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PeriodSymptomLogScreen(
                        state: widget.state,
                        date: DateTime.now(),
                      ),
                    ),
                  ).then((_) => setState(() {}));
                },
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.pink.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Text("😫", style: TextStyle(fontSize: 28)), // Emoji placeholder for animation
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Add how you\\nfeel today",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // 2. Dynamic Stories
              if (_isLoadingStories)
                const Center(child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: CircularProgressIndicator(),
                ))
              else
                ..._getFilteredStories().map((story) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryViewerScreen(story: story),
                        ),
                      );
                    },
                    child: Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.lightBlue.shade200, width: 2),
                        image: story.coverImageUrl != null
                            ? DecorationImage(
                                image: CachedNetworkImageProvider(story.coverImageUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: Colors.orange.shade300,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.7)],
                          ),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              story.category ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              story.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  List<DailyStory> _getFilteredStories() {
    if (_isPregnancyMode) {
      // In pregnancy mode, show stories related to pregnancy
      return _dailyStories.where((s) => s.phases.map((p) => p.toLowerCase()).contains('pregnancy') || s.phases.isEmpty).toList();
    }
    
    // Normal cycle tracking - get current phase
    final String currentPhaseRaw = widget.state.cycInfo().phase.toLowerCase();
    String normalizedPhase = 'follicular'; // Default
    if (currentPhaseRaw.contains('period')) normalizedPhase = 'menstruation';
    if (currentPhaseRaw.contains('follicular') || currentPhaseRaw.contains('building up')) normalizedPhase = 'follicular';
    if (currentPhaseRaw.contains('ovulation')) normalizedPhase = 'ovulation';
    if (currentPhaseRaw.contains('luteal')) normalizedPhase = 'luteal';

    return _dailyStories.where((s) {
      if (s.phases.isEmpty) return true; // Show all if no phase selected
      final loweredPhases = s.phases.map((p) => p.toLowerCase()).toList();
      return loweredPhases.contains(normalizedPhase);
    }).toList();
  }
"""

lines = content.split('\n')

quick_action_idx = -1
for i, l in enumerate(lines):
    if l.startswith("class _QuickAction {"):
        quick_action_idx = i
        break

if quick_action_idx != -1:
    # Walk back to find the closing brace
    for j in range(quick_action_idx - 1, -1, -1):
        if lines[j].strip() == "}":
            end_idx = j
            break
            
    # Insert methods
    new_content_lines = lines[:end_idx] + (fetch_func + widget_code).split('\n') + lines[end_idx:]
    content = '\n'.join(new_content_lines)

# 5. Insert UI right below CalendarWidget
ui_code = """                // ── Daily Stories ──
                FadeInUp(
                  duration: const Duration(milliseconds: 610),
                  child: _buildDailyStoriesSection(),
                ),
                const SizedBox(height: 16),
"""
if "// ── Daily Stories ──" not in content:
    content = content.replace("                // ── Upcoming period banner ──", ui_code + "\n                // ── Upcoming period banner ──")

with open(file_path, 'w') as f:
    f.write(content)
