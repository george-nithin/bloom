import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../state/pregnancy_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_postpartum_daily_log.dart';
import 'act_baby_tracker.dart';
import 'act_postpartum_mood.dart';
import 'act_feeding_tracker.dart';
import '../../services/analytics_service.dart';
import 'package:provider/provider.dart';

class PostpartumHubScreen extends StatefulWidget {
  final Function(int) onTabSelect;
  const PostpartumHubScreen({Key? key, required this.onTabSelect}) : super(key: key);

  @override
  State<PostpartumHubScreen> createState() => _PostpartumHubScreenState();
}

class _PostpartumHubScreenState extends State<PostpartumHubScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<PregnancyState>();
    // Postpartum timeline logic
    int weeksPostpartum = 0;
    if (context.read<BloomState>().postpartumStartDate != null) {
      weeksPostpartum = DateTime.now().difference(context.read<BloomState>().postpartumStartDate!).inDays ~/ 7;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Timeline card
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: BloomColors.primary.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: BloomColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.baby_changing_station, color: BloomColors.primary, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Week $weeksPostpartum Postpartum",
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                        ),
                        Text(
                          DateFormat('MMMM d, yyyy').format(_selectedDate),
                          style: TextStyle(fontSize: 14, color: BloomColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Trackers Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildActionCard(
                  title: "Recovery Log",
                  icon: Icons.healing,
                  color: const Color(0xFFF4A261),
                  onTap: () {
                    AnalyticsService.logEvent(eventType: 'open_postpartum_recovery_log');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PostpartumDailyLogScreen()),
                    );
                  },
                ),
                _buildActionCard(
                  title: "Baby Care",
                  icon: Icons.child_care,
                  color: const Color(0xFF6BCB9B),
                  onTap: () {
                    AnalyticsService.logEvent(eventType: 'open_baby_care');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BabyTrackerScreen()),
                    );
                  },
                ),
                _buildActionCard(
                  title: "Mood & Mental Health",
                  icon: Icons.mood,
                  color: const Color(0xFFB07FD4),
                  onTap: () {
                    AnalyticsService.logEvent(eventType: 'open_postpartum_mood');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PostpartumMoodScreen()),
                    );
                  },
                ),
                _buildActionCard(
                  title: "Feeding Tracker",
                  icon: Icons.restaurant,
                  color: const Color(0xFFE85D75),
                  onTap: () {
                    AnalyticsService.logEvent(eventType: 'open_feeding_tracker');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FeedingTrackerScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "Today's Insight",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.textDark),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [BloomColors.primary, BloomColors.gradientBottom]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.white, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Be kind to yourself. Your body is recovering from an incredible journey. Rest when the baby rests.",
                      style: TextStyle(fontSize: 16, color: Colors.white, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BloomColors.textDark),
            ),
          ],
        ),
      ),
    );
  }
}
