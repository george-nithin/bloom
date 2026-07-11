import re

with open('lib/features/yoga/act_yoga_category_detail.dart', 'r') as f:
    content = f.read()

# Add the customSessions property
old_class_def = """class YogaCategoryDetailScreen extends StatelessWidget {
  final YogaCategory category;

  const YogaCategoryDetailScreen({Key? key, required this.category}) : super(key: key);"""

new_class_def = """class YogaCategoryDetailScreen extends StatelessWidget {
  final YogaCategory category;
  final List<YogaSession>? customSessions;

  const YogaCategoryDetailScreen({Key? key, required this.category, this.customSessions}) : super(key: key);"""

content = content.replace(old_class_def, new_class_def)

# Update build method to use customSessions
old_build_top = """  @override
  Widget build(BuildContext context) {
    final workouts = MockYogaData.workouts.where((w) => w.categoryId == category.id).toList();
    if (workouts.isEmpty) workouts.addAll(MockYogaData.workouts); // fallback"""

new_build_top = """  @override
  Widget build(BuildContext context) {
    List<dynamic> items = [];
    if (customSessions != null && customSessions!.isNotEmpty) {
      items = customSessions!;
    } else {
      items = MockYogaData.workouts.where((w) => w.categoryId == category.id).toList();
      if (items.isEmpty) items.addAll(MockYogaData.workouts); // fallback
    }"""

content = content.replace(old_build_top, new_build_top)

# Update map part
old_map = """                  ...workouts.map((w) => _buildWorkoutCard(context, w)).toList(),"""
new_map = """                  ...items.map((item) {
                    if (item is YogaSession) {
                      return _buildSessionCard(context, item);
                    } else {
                      return _buildWorkoutCard(context, item as YogaWorkout);
                    }
                  }).toList(),"""

content = content.replace(old_map, new_map)

# Add _buildSessionCard
new_session_card = """  Widget _buildSessionCard(BuildContext context, YogaSession session) {
    // We map a YogaSession to a Workout to reuse the player for now
    final tempWorkout = YogaWorkout(
      id: session.id,
      title: session.name,
      durationMinutes: session.timer,
      difficulty: 'All Levels',
      calories: 100,
      equipment: 'Mat',
      illustration: '🧘',
      exercises: [],
    );
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutPlayerScreen(workout: tempWorkout))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: const Color(0xFFFFF0E6), borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: session.mediaUrl != null && session.mediaUrl!.isNotEmpty
                  ? Image.network(session.mediaUrl!, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Text("🧘", style: TextStyle(fontSize: 40)))
                  : const Text("🧘", style: TextStyle(fontSize: 40))
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("${session.timer} min", style: GoogleFonts.outfit(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB07FD4), borderRadius: BorderRadius.circular(12)),
                    child: Text("Start", style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }"""

content = content + "\n\n" + new_session_card

# Add import
content = content.replace("import '../../data/mock_yoga_data.dart';", "import '../../data/mock_yoga_data.dart';\nimport '../../models/yoga_session.dart';")

with open('lib/features/yoga/act_yoga_category_detail.dart', 'w') as f:
    f.write(content)

