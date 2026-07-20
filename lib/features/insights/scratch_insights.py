import sys
import os

insights_path = "/Users/nithin/bloom/lib/features/insights/frag_insights.dart"

with open(insights_path, "r") as f:
    content = f.read()

# Replace the layout in `build`
build_old = """  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100), // padding for bottom nav
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroCard(),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Menstruation & Cycles",
            "Understand your body's natural rhythm",
            [
              _ArticleData("Phases of the Menstrual Cycle", "Learn about the follicular, ovulatory, and luteal phases.", Icons.water_drop, const Color(0xFFFC5C82)),
              _ArticleData("Managing Cramps & Pain", "Natural and medical ways to ease period discomfort.", Icons.healing, const Color(0xFFFC5C82)),
              _ArticleData("Tracking Your Ovulation", "How to identify your most fertile days.", Icons.calendar_month, const Color(0xFFFC5C82)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Pregnancy Journey",
            "Everything from conception to birth",
            [
              _ArticleData("First Trimester Symptoms", "What to expect in the early weeks.", Icons.pregnant_woman, const Color(0xFFFFA751)),
              _ArticleData("Essential Nutrition", "Vitamins and foods for a healthy baby.", Icons.restaurant, const Color(0xFFFFA751)),
              _ArticleData("Preparing for Labor", "Creating your birth plan.", Icons.favorite, const Color(0xFFFFA751)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Postpartum Care",
            "Taking care of yourself after birth",
            [
              _ArticleData("Physical Recovery", "Healing timelines and what's normal.", Icons.accessibility_new, const Color(0xFF6B9BFA)),
              _ArticleData("Postpartum Depression", "Recognizing the signs and getting help.", Icons.psychology, const Color(0xFF6B9BFA)),
              _ArticleData("Breastfeeding Basics", "Tips for a successful nursing journey.", Icons.child_care, const Color(0xFF6B9BFA)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Conditions & Challenges",
            "PCOS, Perimenopause, and other topics",
            [
              _ArticleData("Living with PCOS", "Diet and lifestyle changes that can help.", Icons.bubble_chart, const Color(0xFF9575CD)),
              _ArticleData("Perimenopause Explained", "Navigating the transition before menopause.", Icons.wb_twilight, const Color(0xFF9575CD)),
              _ArticleData("Hormonal Imbalances", "How hormones affect your daily life.", Icons.balance, const Color(0xFF9575CD)),
            ],
          ),
          const SizedBox(height: 24),
          _buildAssessmentSection(context),
        ],
      ),
    );
  }"""

build_new = """  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100), // padding for bottom nav
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroCard(),
          const SizedBox(height: 32),
          _buildAssessmentSection(context),
          const SizedBox(height: 32),
          _buildCategorySection(
            "Menstruation & Cycles",
            "Understand your body's natural rhythm",
            [
              _ArticleData("Phases of the Menstrual Cycle", "Learn about the follicular, ovulatory, and luteal phases.", Icons.water_drop, const Color(0xFFFC5C82)),
              _ArticleData("Managing Cramps & Pain", "Natural and medical ways to ease period discomfort.", Icons.healing, const Color(0xFFFC5C82)),
              _ArticleData("Tracking Your Ovulation", "How to identify your most fertile days.", Icons.calendar_month, const Color(0xFFFC5C82)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Pregnancy Journey",
            "Everything from conception to birth",
            [
              _ArticleData("First Trimester Symptoms", "What to expect in the early weeks.", Icons.pregnant_woman, const Color(0xFFFFA751)),
              _ArticleData("Essential Nutrition", "Vitamins and foods for a healthy baby.", Icons.restaurant, const Color(0xFFFFA751)),
              _ArticleData("Preparing for Labor", "Creating your birth plan.", Icons.favorite, const Color(0xFFFFA751)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Postpartum Care",
            "Taking care of yourself after birth",
            [
              _ArticleData("Physical Recovery", "Healing timelines and what's normal.", Icons.accessibility_new, const Color(0xFF6B9BFA)),
              _ArticleData("Postpartum Depression", "Recognizing the signs and getting help.", Icons.psychology, const Color(0xFF6B9BFA)),
              _ArticleData("Breastfeeding Basics", "Tips for a successful nursing journey.", Icons.child_care, const Color(0xFF6B9BFA)),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Conditions & Challenges",
            "PCOS, Perimenopause, and other topics",
            [
              _ArticleData("Living with PCOS", "Diet and lifestyle changes that can help.", Icons.bubble_chart, const Color(0xFF9575CD)),
              _ArticleData("Perimenopause Explained", "Navigating the transition before menopause.", Icons.wb_twilight, const Color(0xFF9575CD)),
              _ArticleData("Hormonal Imbalances", "How hormones affect your daily life.", Icons.balance, const Color(0xFF9575CD)),
            ],
          ),
        ],
      ),
    );
  }"""

if build_old in content:
    content = content.replace(build_old, build_new)
else:
    print("Could not find build_old")
    sys.exit(1)


# Replace the old Assessment code
# We find everything from _buildAssessmentSection to the end of the file, then replace it.
assessment_start_str = "  Widget _buildAssessmentSection(BuildContext context) {"
start_idx = content.find(assessment_start_str)

if start_idx == -1:
    print("Could not find _buildAssessmentSection")
    sys.exit(1)

article_data_str = """class _ArticleData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  _ArticleData(this.title, this.subtitle, this.icon, this.color);
}"""

content = content[:start_idx]

new_assessments = """  Widget _buildAssessmentSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Clinical Self-Assessments",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Take a deep dive into your symptoms securely.",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFA89B94),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            children: [
              _buildAssessmentCard(
                context: context,
                title: "PCOS Assessment",
                subtitle: "Evaluate symptoms related to Polycystic Ovary Syndrome.",
                emoji: "✿",
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFF9575CD), Color(0xFFB39DDB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => AssessmentIntroPage(config: pcosAssessmentConfig, state: state)
                  ));
                },
              ),
              _buildAssessmentCard(
                context: context,
                title: "Endometriosis Assessment",
                subtitle: "Check symptoms associated with Endometriosis.",
                emoji: "🎗️",
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFFFC5C82), Color(0xFFFF8FA3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => AssessmentIntroPage(config: endometriosisAssessmentConfig, state: state)
                  ));
                },
              ),
              _buildAssessmentCard(
                context: context,
                title: "PMDD Assessment",
                subtitle: "Evaluate signs of Premenstrual Dysphoric Disorder.",
                emoji: "🎢",
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFFFFA751), Color(0xFFFFCC80)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => AssessmentIntroPage(config: pmddAssessmentConfig, state: state)
                  ));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssessmentCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String emoji,
    required LinearGradient backgroundGradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16, bottom: 8),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: backgroundGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: backgroundGradient.colors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Take Test",
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  _ArticleData(this.title, this.subtitle, this.icon, this.color);
}
"""

content += new_assessments

with open(insights_path, "w") as f:
    f.write(content)

