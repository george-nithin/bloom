import 'package:flutter/material.dart';

import '../../models/article.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_article_view.dart';
import 'package:provider/provider.dart';

class ArticleListScreen extends StatefulWidget {
  final String? initialPhase; // 'pregnancy' | 'period' | 'postpartum' | 'general'

  const ArticleListScreen({Key? key, this.initialPhase}) : super(key: key);

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen> {
  String _selectedPhase = 'all';

  static const _phases = [
    {'key': 'all',        'label': 'All',        'emoji': '🌸', 'color': 0xFFB07FD4},
    {'key': 'period',     'label': 'Period',     'emoji': '🩸', 'color': 0xFFE85D75},
    {'key': 'pregnancy',  'label': 'Pregnancy',  'emoji': '🤰', 'color': 0xFFFF9950},
    {'key': 'postpartum', 'label': 'Postpartum', 'emoji': '🍼', 'color': 0xFF6BBFB5},
    {'key': 'general',    'label': 'General',    'emoji': '💡', 'color': 0xFF6BCB9B},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPhase != null) _selectedPhase = widget.initialPhase!;
    final bloom = context.read<BloomState>();
    if (bloom.articles.isEmpty) {
      bloom.fetchArticlesFromSupabase();
    }
  }

  List<Article> get _filtered {
    if (_selectedPhase == 'all') {
      return context.read<BloomState>().articles.where((a) => a.isPublished).toList();
    }
    return context.read<BloomState>().articlesForPhase(_selectedPhase);
  }

  Map<String, List<Article>> get _grouped {
    final Map<String, List<Article>> grouped = {};
    for (final a in _filtered) {
      grouped.putIfAbsent(a.category, () => []).add(a);
    }
    return grouped;
  }

  Color _phaseColor(String key) {
    final p = _phases.firstWhere((e) => e['key'] == key, orElse: () => _phases[0]);
    return Color(p['color'] as int);
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final grouped = _grouped;

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Articles & Guides',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Phase filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _phases.map((p) {
                  final key = p['key'] as String;
                  final isSelected = _selectedPhase == key;
                  final color = Color(p['color'] as int);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPhase = key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? color : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(p['emoji'] as String, style: const TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            p['label'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Article list grouped by category
          Expanded(
            child: context.read<BloomState>().articles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📖', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 16),
                        Text('No articles available yet',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                        const SizedBox(height: 8),
                        Text('Check back soon!',
                            style: TextStyle(color: BloomColors.textMuted)),
                      ],
                    ),
                  )
                : grouped.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🔍', style: TextStyle(fontSize: 56)),
                            const SizedBox(height: 16),
                            Text('No articles for this phase',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                          ],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(12),
                        children: grouped.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category heading
                              Padding(
                                padding: const EdgeInsets.only(bottom: 14, top: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: _phaseColor(_selectedPhase == 'all' ? 'general' : _selectedPhase),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: BloomColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Articles in this category
                              ...entry.value.map((article) => _buildArticleCard(article)),
                              const SizedBox(height: 12),
                            ],
                          );
                        }).toList(),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleCard(Article article) {
    final firstPhase = article.phase.isNotEmpty
        ? _phases.firstWhere(
            (e) => e['key'] == article.phase.first,
            orElse: () => {'emoji': '🌸', 'label': article.phase.first, 'color': 0xFFF9388F},
          )
        : null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ArticleViewScreen(article: article)),
      ),
      child: Container(
        height: 214,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image or Bloom gradient fallback
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFD6E2), Color(0xFFFFE9DD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: article.heroImageUrl != null &&
                        article.heroImageUrl!.isNotEmpty
                    ? Image.network(
                        article.heroImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildImagePlaceholder(214),
                      )
                    : _buildImagePlaceholder(214),
              ),

              // Editorial dark gradient scrim for crisp white text
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.82),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Top phase pill & bottom headline
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (firstPhase != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '${firstPhase['emoji']} ${firstPhase['label']}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                    if (article.description != null &&
                        article.description!.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        article.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.84),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFD6E2), Color(0xFFFFE9DD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.auto_stories_rounded,
          color: BloomColors.primary.withValues(alpha: 0.45),
          size: 44,
        ),
      ),
    );
  }
}
