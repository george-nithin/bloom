import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../state/bloom_state.dart';
import '../assessments/screens/assessment_intro_page.dart';
import '../assessments/repository/pcos_assessment.dart';
import '../assessments/repository/endometriosis_assessment.dart';
import '../assessments/repository/pmdd_assessment.dart';
import '../reports/act_lab_report_analyzer.dart';
import '../../widgets/ad_banner_widget.dart';
import '../../widgets/ad_video_button_widget.dart';

class InsightsTab extends StatelessWidget {
  final BloomState state;

  const InsightsTab({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100), // padding for bottom nav
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            duration: const Duration(milliseconds: 600),
            child: _buildHeroCard(),
          ),
          const SizedBox(height: 20),
          ZoomIn(
            duration: const Duration(milliseconds: 600),
            child: _buildLabReportBanner(context),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: AdVideoButtonWidget(
              title: "Watch Video Ad to Unlock All Health Reports 🎬",
              onRewardUnlocked: () {},
            ),
          ),
          const SizedBox(height: 16),
          const AdBannerWidget(),
          const SizedBox(height: 16),
          FadeInUp(
            duration: const Duration(milliseconds: 650),
            child: _buildAssessmentSection(context),
          ),
          const SizedBox(height: 32),
          _buildCategorySection(
            "Menstruation & Cycles",
            "Understand your body's natural rhythm",
            [
              _ArticleData(
                "Phases of the Menstrual Cycle",
                "Learn about the follicular, ovulatory, and luteal phases.",
                Icons.water_drop,
                const Color(0xFFFC5C82),
              ),
              _ArticleData(
                "Managing Cramps & Pain",
                "Natural and medical ways to ease period discomfort.",
                Icons.healing,
                const Color(0xFFFC5C82),
              ),
              _ArticleData(
                "Tracking Your Ovulation",
                "How to identify your most fertile days.",
                Icons.calendar_month,
                const Color(0xFFFC5C82),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Pregnancy Journey",
            "Everything from conception to birth",
            [
              _ArticleData(
                "First Trimester Symptoms",
                "What to expect in the early weeks.",
                Icons.pregnant_woman,
                const Color(0xFFFFA751),
              ),
              _ArticleData(
                "Essential Nutrition",
                "Vitamins and foods for a healthy baby.",
                Icons.restaurant,
                const Color(0xFFFFA751),
              ),
              _ArticleData(
                "Preparing for Labor",
                "Creating your birth plan.",
                Icons.favorite,
                const Color(0xFFFFA751),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Postpartum Care",
            "Taking care of yourself after birth",
            [
              _ArticleData(
                "Physical Recovery",
                "Healing timelines and what's normal.",
                Icons.accessibility_new,
                const Color(0xFF6B9BFA),
              ),
              _ArticleData(
                "Postpartum Depression",
                "Recognizing the signs and getting help.",
                Icons.psychology,
                const Color(0xFF6B9BFA),
              ),
              _ArticleData(
                "Breastfeeding Basics",
                "Tips for a successful nursing journey.",
                Icons.child_care,
                const Color(0xFF6B9BFA),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            "Conditions & Challenges",
            "PCOS, Perimenopause, and other topics",
            [
              _ArticleData(
                "Living with PCOS",
                "Diet and lifestyle changes that can help.",
                Icons.bubble_chart,
                const Color(0xFF9575CD),
              ),
              _ArticleData(
                "Perimenopause Explained",
                "Navigating the transition before menopause.",
                Icons.wb_twilight,
                const Color(0xFF9575CD),
              ),
              _ArticleData(
                "Hormonal Imbalances",
                "How hormones affect your daily life.",
                Icons.balance,
                const Color(0xFF9575CD),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFC5C82), Color(0xFFFFB1CD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFC5C82).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "Daily Insight",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Your body is unique. Listen to it, understand it, and nurture it.",
            style: GoogleFonts.caveat(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabReportBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFC5C82), Color(0xFFFF8DA9)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.document_scanner,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Medical & Lab OCR",
                      style: GoogleFonts.caveat(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "AI REPORT",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFC5C82),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "Upload blood PDFs to extract markers & get actionable improvement plans.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFA89B94),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LabReportAnalyzerScreen(state: state),
                      ),
                    );
                  },
                  child: Row(
                    children: const [
                      Text(
                        "Scan & Analyze Report",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFC5C82),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: Color(0xFFFC5C82),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    String subtitle,
    List<_ArticleData> articles,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Color(0xFFA89B94)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: articles.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              return _buildArticleCard(articles[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildArticleCard(_ArticleData article) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16, bottom: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: article.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(article.icon, color: article.color, size: 28),
          ),
          const Spacer(),
          Text(
            article.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D1B14),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            article.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentSection(BuildContext context) {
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
                style: TextStyle(fontSize: 14, color: Color(0xFFA89B94)),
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
                subtitle:
                    "Evaluate symptoms related to Polycystic Ovary Syndrome.",
                emoji: "✿",
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFF9575CD), Color(0xFFB39DDB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AssessmentIntroPage(
                        config: pcosAssessmentConfig,
                        state: state,
                      ),
                    ),
                  );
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AssessmentIntroPage(
                        config: endometriosisAssessmentConfig,
                        state: state,
                      ),
                    ),
                  );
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AssessmentIntroPage(
                        config: pmddAssessmentConfig,
                        state: state,
                      ),
                    ),
                  );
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
            ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
