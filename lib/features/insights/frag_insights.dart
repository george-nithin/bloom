import 'dart:math' as math;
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

class InsightsTab extends StatefulWidget {
  final BloomState state;

  const InsightsTab({Key? key, required this.state}) : super(key: key);

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 150, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: const _AestheticSearchBar(),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "DAILY INSIGHTS",
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.trending_up_rounded,
                            size: 12,
                            color: const Color(0xFFFC5C82),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Trending",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFFC5C82),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: _SwipeableInsightStack(insights: _seedInsights()),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ZoomIn(
                  duration: const Duration(milliseconds: 600),
                  child: _buildLabReportWidget(context),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AdVideoButtonWidget(
                  title: "Watch Video Ad to Unlock All Health Reports 🎬",
                  onRewardUnlocked: () {},
                ),
              ),
              const SizedBox(height: 30),
              FadeInUp(
                duration: const Duration(milliseconds: 650),
                child: _buildAssessmentSection(context),
              ),
              const SizedBox(height: 32),
              _buildPhotoSection("Just added", [
                _PhotoCardData(
                  "What happens post-C-section?",
                  Icons.pregnant_woman_rounded,
                  const [Color(0xFFE0B49A), Color(0xFFF3D3BC)],
                ),
                _PhotoCardData(
                  "How to birth your placenta",
                  Icons.medical_information_rounded,
                  const [Color(0xFF9AC1E0), Color(0xFFBFD9F0)],
                ),
                _PhotoCardData(
                  "Pregnancy discharge decoded",
                  Icons.water_drop_rounded,
                  const [Color(0xFFA8D5BA), Color(0xFFCBEBD6)],
                ),
                _PhotoCardData(
                  "Twin symptoms: fact vs myth",
                  Icons.diversity_3_rounded,
                  const [Color(0xFFE0A8B4), Color(0xFFF0C9D2)],
                ),
              ]),
              const SizedBox(height: 30),
              _buildPhotoSection("Nutrition need to know", [
                _PhotoCardData(
                  "How to eat safely while pregnant",
                  Icons.restaurant_rounded,
                  const [Color(0xFFA8D5BA), Color(0xFFCBEBD6)],
                ),
                _PhotoCardData(
                  "Your vegetarian pregnancy meal plan",
                  Icons.eco_rounded,
                  const [Color(0xFFB8D48A), Color(0xFFD7E8BA)],
                ),
                _PhotoCardData(
                  "Iron rich foods to add today",
                  Icons.local_florist_rounded,
                  const [Color(0xFFE0C79A), Color(0xFFF0DFC0)],
                ),
              ]),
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
              const SizedBox(height: 34),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildDoctorQnaHeader(),
              ),
              const SizedBox(height: 16),
              ..._seedDoctorQna().map(
                (q) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: _DoctorQnaCard(data: q),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const Positioned(left: 0, right: 0, bottom: 0, child: _StickyAdBar()),
      ],
    );
  }

  Widget _buildLabReportWidget(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LabReportAnalyzerScreen(state: widget.state),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF8F6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFCDEBE3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF34B7A7), Color(0xFF6FD3C4)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.biotech_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Lab & Medical OCR",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F3D38),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "AI",
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF34B7A7),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Scan blood reports for instant insights",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF5C7C76),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF34B7A7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssessmentSection(BuildContext context) {
    final tests = [
      _AssessmentData(
        title: "PCOS Assessment",
        subtitle: "Evaluate symptoms of Polycystic Ovary Syndrome",
        icon: Icons.shield_moon_rounded,
        accent: const Color(0xFF9575CD),
        lastResult: "Moderate risk",
        lastTaken: DateTime.now().subtract(const Duration(days: 18)),
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(
              config: pcosAssessmentConfig,
              state: widget.state,
            ),
          ),
        ),
      ),
      _AssessmentData(
        title: "Endometriosis Assessment",
        subtitle: "Check symptoms associated with Endometriosis",
        icon: Icons.shield_rounded,
        accent: const Color(0xFFFC5C82),
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(
              config: endometriosisAssessmentConfig,
              state: widget.state,
            ),
          ),
        ),
      ),
      _AssessmentData(
        title: "PMDD Assessment",
        subtitle: "Evaluate signs of Premenstrual Dysphoric Disorder",
        icon: Icons.shield_outlined,
        accent: const Color(0xFFFFA751),
        lastResult: "Low risk",
        lastTaken: DateTime.now().subtract(const Duration(days: 4)),
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(
              config: pmddAssessmentConfig,
              state: widget.state,
            ),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Clinical Self-Assessments",
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "🔥 HOT TOPIC",
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFC5C82),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "Take a deep dive into your symptoms securely",
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFFA89B94),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            clipBehavior: Clip.none,
            itemCount: tests.length,
            itemBuilder: (ctx, i) => _AssessmentCard(data: tests[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorQnaHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Ask the Experts",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Real questions, answered by real doctors",
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFFA89B94),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoSection(String title, List<_PhotoCardData> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D1B14),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 182,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            clipBehavior: Clip.none,
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final item = items[i];
              return Container(
                width: 168,
                margin: const EdgeInsets.only(right: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 132,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: item.gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Icon(
                          item.icon,
                          size: 44,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2D1B14),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            clipBehavior: Clip.none,
            itemCount: articles.length,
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
}

// ------------------------------------------------------------------
// Aesthetic search bar
// ------------------------------------------------------------------

class _AestheticSearchBar extends StatelessWidget {
  const _AestheticSearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFFF6F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFFFE1E9), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFC5C82).withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFC5C82), Color(0xFFFF8DA9)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Search symptoms, articles, topics...",
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: const Color(0xFFA89B94),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.tune_rounded,
                  size: 20,
                  color: const Color(0xFFFC5C82).withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Swipeable "storytelling" community insight card stack
// ------------------------------------------------------------------

class _CommunityInsight {
  final String name;
  final String role;
  final String question;
  final String answers;
  final String views;
  final List<String> tags;
  final List<Color> gradient;
  bool liked;

  _CommunityInsight({
    required this.name,
    required this.role,
    required this.question,
    required this.answers,
    required this.views,
    required this.tags,
    required this.gradient,
    this.liked = false,
  });
}

List<_CommunityInsight> _seedInsights() => [
  _CommunityInsight(
    name: "Lena",
    role: "Mental Health Student",
    question: "Why do I feel overwhelmed even on quiet days?",
    answers: "1k answers",
    views: "80k views",
    tags: const ["stress", "mindset", "balance"],
    gradient: const [Color(0xFFEAF6F1), Color(0xFFDDEFE8)],
  ),
  _CommunityInsight(
    name: "Maya",
    role: "Doula & Birth Coach",
    question: "Is it normal to cry for no reason in the third trimester?",
    answers: "842 answers",
    views: "62k views",
    tags: const ["emotions", "pregnancy"],
    gradient: const [Color(0xFFFDEFE7), Color(0xFFFBE1D3)],
  ),
  _CommunityInsight(
    name: "Priya",
    role: "Nutrition Coach",
    question: "Can what I eat actually shorten my cycle?",
    answers: "1.2k answers",
    views: "94k views",
    tags: const ["nutrition", "cycle"],
    gradient: const [Color(0xFFF2ECFB), Color(0xFFE6DAF7)],
  ),
  _CommunityInsight(
    name: "Sara",
    role: "Postpartum Nurse",
    question: "How long is too long to still feel exhausted after birth?",
    answers: "530 answers",
    views: "38k views",
    tags: const ["postpartum", "energy"],
    gradient: const [Color(0xFFE6F2FB), Color(0xFFD4E9F8)],
  ),
];

class _SwipeableInsightStack extends StatefulWidget {
  final List<_CommunityInsight> insights;
  const _SwipeableInsightStack({required this.insights});

  @override
  State<_SwipeableInsightStack> createState() => _SwipeableInsightStackState();
}

class _SwipeableInsightStackState extends State<_SwipeableInsightStack>
    with SingleTickerProviderStateMixin {
  late List<_CommunityInsight> _stack;
  late AnimationController _controller;
  Animation<double>? _snapAnimation;
  double _dragExtent = 0;
  static const double _threshold = 90;
  static const double _maxDrag = 200;

  @override
  void initState() {
    super.initState();
    _stack = List.of(widget.insights);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _controller.addListener(() {
      if (_snapAnimation != null) {
        setState(() => _dragExtent = _snapAnimation!.value);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() {
      _dragExtent = (_dragExtent + d.delta.dx).clamp(-_maxDrag, _maxDrag);
    });
  }

  void _onPanEnd(DragEndDetails d) {
    final confirmed = _dragExtent.abs() > _threshold;
    final target = confirmed
        ? (_dragExtent.isNegative ? -_maxDrag : _maxDrag)
        : 0.0;
    _snapAnimation = Tween<double>(
      begin: _dragExtent,
      end: target,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        if (confirmed) {
          // Move the front card to the back
          final front = _stack.removeAt(0);
          _stack.add(front);
        }
        _dragExtent = 0;
      });
      _controller.value = 0;
      _snapAnimation = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _stack.take(3).toList();
    final progress = (_dragExtent.abs() / _threshold).clamp(0.0, 1.0);
    final direction = _dragExtent.isNegative ? -1.0 : 1.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = math.min(340.0, constraints.maxWidth);
        return SizedBox(
          height: 218,
          child: GestureDetector(
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                for (int depth = visible.length - 1; depth >= 0; depth--)
                  _buildCard(
                    visible[depth],
                    depth,
                    progress,
                    direction,
                    cardWidth,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(
    _CommunityInsight data,
    int depth,
    double progress,
    double direction,
    double width,
  ) {
    double scale;
    double dy;
    double opacity;
    double rotation;
    double dx;

    if (depth == 0) {
      // Front card - slides and rotates, then goes to back
      final dragProgress = _dragExtent.abs() / _threshold;

      // Horizontal slide
      dx = _dragExtent;

      // Scale down slightly
      scale = 1.0 - (0.08 * dragProgress);

      // Move up slightly
      dy = -10.0 * dragProgress;

      // Always visible
      opacity = 1.0;

      // Rotation for natural feel
      rotation = direction * 0.1 * dragProgress;
    } else {
      // Back cards - stay in place
      dx = 0;

      // Scale based on depth
      scale = 1.0 - (depth * 0.05);

      // Vertical offset
      dy = 10.0 * depth;

      // Slight opacity reduction
      opacity = 1.0 - (depth * 0.08);

      rotation = 0;
    }

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: rotation,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: _InsightCard(
              key: ValueKey(data.name),
              data: data,
              width: width,
              interactive: depth == 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightCard extends StatefulWidget {
  final _CommunityInsight data;
  final double width;
  final bool interactive;

  const _InsightCard({
    Key? key,
    required this.data,
    required this.width,
    required this.interactive,
  }) : super(key: key);

  @override
  State<_InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<_InsightCard> {
  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Container(
      width: widget.width,
      height: 200,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: d.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                child: Icon(
                  Icons.person,
                  size: 18,
                  color: Colors.black.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      d.role,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.black.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.interactive
                    ? () => setState(() {
                        d.liked = !d.liked;
                      })
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Icon(
                    d.liked ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: d.liked
                        ? const Color(0xFFFC5C82)
                        : const Color(0xFF6B9BFA),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Text(
              d.question,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.28,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),
          Text(
            "${d.answers}  •  ${d.views}",
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.black.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: d.tags
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Sticky bottom ad bar
// ------------------------------------------------------------------

class _StickyAdBar extends StatelessWidget {
  const _StickyAdBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: const AdBannerWidget(),
    );
  }
}

// ------------------------------------------------------------------
// Clinical self-assessment cards
// ------------------------------------------------------------------

class _AssessmentData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final void Function(BuildContext) onTap;
  final String? lastResult;
  final DateTime? lastTaken;

  _AssessmentData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.lastResult,
    this.lastTaken,
  });
}

class _AssessmentCard extends StatelessWidget {
  final _AssessmentData data;
  const _AssessmentCard({required this.data});

  String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d).inDays;
    if (diff <= 0) return "today";
    if (diff == 1) return "1 day ago";
    if (diff < 30) return "$diff days ago";
    return "${(diff / 30).floor()} mo ago";
  }

  @override
  Widget build(BuildContext context) {
    final taken = data.lastTaken != null;
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 126,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: data.accent.withValues(alpha: 0.06)),
                CustomPaint(
                  painter: _GridPainter(
                    color: data.accent.withValues(alpha: 0.14),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          data.accent,
                          data.accent.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: data.accent.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(data.icon, color: Colors.white, size: 30),
                  ),
                ),
                if (taken)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 12,
                            color: data.accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            "Taken",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: data.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    color: const Color(0xFFA89B94),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 14,
                  child: taken
                      ? Text(
                          "${data.lastResult ?? ''} · ${_formatDate(data.lastTaken!)}",
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: data.accent,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => data.onTap(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: taken ? Colors.white : data.accent,
                      foregroundColor: taken ? data.accent : Colors.white,
                      side: taken
                          ? BorderSide(
                              color: data.accent.withValues(alpha: 0.4),
                            )
                          : null,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      taken ? "Retake Test" : "Take Test",
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 20.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ------------------------------------------------------------------
// Photo-style category cards (image feed style)
// ------------------------------------------------------------------

class _PhotoCardData {
  final String title;
  final IconData icon;
  final List<Color> gradient;
  _PhotoCardData(this.title, this.icon, this.gradient);
}

// ------------------------------------------------------------------
// Doctor Q&A ("Ask the Experts") cards
// ------------------------------------------------------------------

class _DoctorQna {
  final String doctorName;
  final String specialty;
  final String question;
  final String snippet;
  _DoctorQna(this.doctorName, this.specialty, this.question, this.snippet);
}

List<_DoctorQna> _seedDoctorQna() => [
  _DoctorQna(
    "Dr. Anika Rao",
    "OB-GYN",
    "Is spotting between periods always a concern?",
    "Not always — but if it happens repeatedly, it's worth tracking and mentioning at your next visit.",
  ),
  _DoctorQna(
    "Dr. Farah Iqbal",
    "Endocrinologist",
    "Can stress really delay ovulation?",
    "Yes — cortisol can suppress the hormones that trigger ovulation, especially under sustained stress.",
  ),
  _DoctorQna(
    "Dr. Meera Nair",
    "Reproductive Health",
    "What's a normal luteal phase length?",
    "Typically 11 to 17 days. Consistently shorter phases can sometimes affect fertility.",
  ),
];

class _DoctorQnaCard extends StatelessWidget {
  final _DoctorQna data;
  const _DoctorQnaCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF2E9E6)),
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
          Text(
            data.question,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D1B14),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.snippet,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF7A6F6A),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(
                  0xFF6B9BFA,
                ).withValues(alpha: 0.15),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 14,
                  color: Color(0xFF6B9BFA),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.doctorName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      data.specialty,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 12,
                      color: Color(0xFF34B7A7),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      "Answered",
                      style: GoogleFonts.inter(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF34B7A7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
