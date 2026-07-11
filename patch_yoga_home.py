import re

with open('lib/features/yoga/act_yoga_home.dart', 'r') as f:
    content = f.read()

# Replace _buildGeneralWorkouts
old_general = """  Widget _buildGeneralWorkouts() {
    final categories = MockYogaData.categories;
    return _buildSection(
      title: "General Yoga Workouts",
      child: SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => YogaCategoryDetailScreen(category: cat)));
              },
              child: Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withOpacity(0.2))
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E6),
                        borderRadius: BorderRadius.circular(16)
                      ),
                      child: Center(child: Text(cat.illustration, style: const TextStyle(fontSize: 30))),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(cat.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("${cat.workoutCount} Workouts", style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }"""

new_general = """  Widget _buildGeneralWorkouts() {
    final Map<String, List<dynamic>> categoryMap = {};
    for (var session in widget.state.yogaSessions) {
      final catName = session.category?.isNotEmpty == true ? session.category! : 'General';
      categoryMap.putIfAbsent(catName, () => []).add(session);
    }
    
    final categories = categoryMap.keys.toList();

    return _buildSection(
      title: "General & Categorized Yoga",
      child: SizedBox(
        height: 120,
        child: categories.isEmpty ? const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text("No sessions available yet."),
        ) : ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final catTitle = categories[index];
            final sessions = categoryMap[catTitle]!;
            
            return GestureDetector(
              onTap: () {
                // We map this to a mock category just to use the existing screen, 
                // but ideally YogaCategoryDetailScreen takes the string and the state
                final tempCat = YogaCategory(
                  id: catTitle,
                  title: catTitle,
                  description: 'Workouts in $catTitle category.',
                  illustration: '🧘',
                  benefits: 'Various physical and mental benefits.',
                  workoutCount: sessions.length,
                  durationRange: '10-30 min'
                );
                Navigator.push(context, MaterialPageRoute(builder: (context) => YogaCategoryDetailScreen(category: tempCat, customSessions: sessions.cast())));
              },
              child: Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withOpacity(0.2))
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E6),
                        borderRadius: BorderRadius.circular(16)
                      ),
                      child: const Center(child: Text("🧘", style: TextStyle(fontSize: 30))),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(catTitle, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("${sessions.length} Workouts", style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }"""
  
if old_general in content:
    content = content.replace(old_general, new_general)
else:
    print("Could not find _buildGeneralWorkouts block")

with open('lib/features/yoga/act_yoga_home.dart', 'w') as f:
    f.write(content)

