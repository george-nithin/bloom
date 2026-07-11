import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/article.dart';
import '../../models/guide.dart';
import '../../theme/bloom_theme.dart';

// Supports both old EducationalGuide and new Article
class ArticleViewScreen extends StatelessWidget {
  final Article? article;
  final EducationalGuide? guide;

  const ArticleViewScreen({Key? key, this.article, this.guide})
      : assert(article != null || guide != null, 'Must provide article or guide'),
        super(key: key);

  String get _title => article?.title ?? guide?.title ?? '';
  String? get _content => article?.content ?? guide?.content;
  String get _category => article?.category ?? guide?.category ?? '';
  String? get _heroImageUrl => article?.heroImageUrl;
  List<String> get _extraImages => article?.extraImages ?? [];
  List<ArticleProduct> get _products => article?.products ?? [];
  String? get _description => article?.description;
  List<String> get _phases => article?.phase ?? [];

  static const _phaseMap = {
    'pregnancy':  {'label': 'Pregnancy',  'emoji': '🤰', 'color': 0xFFFF9950},
    'period':     {'label': 'Period',     'emoji': '🩸', 'color': 0xFFE85D75},
    'postpartum': {'label': 'Postpartum', 'emoji': '🍼', 'color': 0xFF6BBFB5},
    'general':    {'label': 'General',    'emoji': '💡', 'color': 0xFF6BCB9B},
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: CustomScrollView(
        slivers: [
          // Collapsing hero
          SliverAppBar(
            expandedHeight: _heroImageUrl != null ? 280 : 80,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _heroImageUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _heroImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _coloredHeroFallback(),
                        ),
                        // Bottom gradient overlay for readability
                        Positioned(
                          bottom: 0, left: 0, right: 0, height: 120,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : _coloredHeroFallback(),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Category + Phase badges
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(label: _category, color: BloomColors.primary),
                    ..._phases.map((p) {
                      final info = _phaseMap[p] ?? {'label': p, 'emoji': '🌸', 'color': 0xFFB07FD4};
                      return _Chip(
                        label: '${info['emoji']} ${info['label']}',
                        color: Color(info['color'] as int),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  _title,
                  style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: BloomColors.textDark, height: 1.2),
                ),

                // Description
                if (_description != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _description!,
                    style: GoogleFonts.outfit(fontSize: 16, color: BloomColors.textMuted, height: 1.6, fontStyle: FontStyle.italic),
                  ),
                ],

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 20),

                // Markdown body
                if (_content != null)
                  MarkdownBody(
                    data: _content!,
                    styleSheet: MarkdownStyleSheet(
                      p: GoogleFonts.outfit(fontSize: 16, color: const Color(0xFF4A3F3A), height: 1.7),
                      h1: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                      h2: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: BloomColors.textDark),
                      h3: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: BloomColors.textDark),
                      blockquoteDecoration: BoxDecoration(
                        color: BloomColors.primary.withValues(alpha: 0.07),
                        border: Border(left: BorderSide(color: BloomColors.primary, width: 4)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      blockquote: GoogleFonts.outfit(fontSize: 15, color: BloomColors.textMuted, fontStyle: FontStyle.italic),
                      listBullet: GoogleFonts.outfit(fontSize: 16, color: BloomColors.primary),
                      strong: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                    ),
                  ),

                // Extra images gallery
                if (_extraImages.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Text('Gallery', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _extraImages.length,
                      itemBuilder: (context, i) {
                        return GestureDetector(
                          onTap: () => _showImageFullscreen(context, _extraImages[i]),
                          child: Container(
                            width: 220,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              _extraImages[i],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // Products section
                if (_products.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: BloomColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text('Recommended Products',
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ..._products.map((product) => _buildProductCard(context, product)),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coloredHeroFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF7E98), Color(0xFFB07FD4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(child: Icon(Icons.article_outlined, color: Colors.white, size: 48)),
    );
  }

  Widget _buildProductCard(BuildContext context, ArticleProduct product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: product.imageUrl != null
                ? Image.network(product.imageUrl!, width: 72, height: 72, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _productImageFallback())
                : _productImageFallback(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                if (product.link != null) ...[
                  const SizedBox(height: 6),
                  Text(product.link!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(fontSize: 12, color: BloomColors.textMuted)),
                ],
              ],
            ),
          ),
          if (product.link != null)
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(product.link!);
                if (uri != null && await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              style: TextButton.styleFrom(
                backgroundColor: BloomColors.primary.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: Text('Shop', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: BloomColors.primary, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _productImageFallback() {
    return Container(
      width: 72, height: 72,
      decoration: BoxDecoration(
        color: BloomColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.shopping_bag_outlined, color: BloomColors.primary, size: 32),
    );
  }

  void _showImageFullscreen(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(child: Image.network(url, fit: BoxFit.contain)),
            Positioned(
              top: 40, right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable chip ───────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
