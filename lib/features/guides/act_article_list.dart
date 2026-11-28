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
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleViewScreen(article: article))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            if (article.heroImageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  article.heroImageUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildImagePlaceholder(160),
                ),
              )
            else
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: _buildImagePlaceholder(100),
              ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Phase badges
                  Wrap(
                    spacing: 6,
                    children: article.phase.map((p) {
                      final phase = _phases.firstWhere((e) => e['key'] == p, orElse: () => {'emoji': '🌸', 'label': p, 'color': 0xFFB07FD4});
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(phase['color'] as int).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${phase['emoji']} ${phase['label']}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(phase['color'] as int)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(article.title,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BloomColors.textDark, height: 1.3)),
                  if (article.description != null) ...[
                    const SizedBox(height: 6),
                    Text(article.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, color: BloomColors.textMuted, height: 1.5)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (article.products.isNotEmpty) ...[
                        const Icon(Icons.shopping_bag_outlined, size: 14, color: BloomColors.textMuted),
                        const SizedBox(width: 4),
                        Text('${article.products.length} product${article.products.length > 1 ? 's' : ''}',
                            style: TextStyle(fontSize: 12, color: BloomColors.textMuted)),
                        const SizedBox(width: 12),
                      ],
                      if (article.extraImages.isNotEmpty) ...[
                        const Icon(Icons.photo_library_outlined, size: 14, color: BloomColors.textMuted),
                        const SizedBox(width: 4),
                        Text('${article.extraImages.length} image${article.extraImages.length > 1 ? 's' : ''}',
                            style: TextStyle(fontSize: 12, color: BloomColors.textMuted)),
                        const SizedBox(width: 12),
                      ],
                      const Spacer(),
                      Text('Read →', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [BloomColors.primary.withValues(alpha: 0.2), BloomColors.primary.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(child: Icon(Icons.article_outlined, color: BloomColors.primary, size: 40)),
    );
  }
}
