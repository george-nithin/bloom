import 'dart:io';
import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';
import '../../services/analytics_service.dart';
import '../../utils/currency_util.dart';
import 'package:provider/provider.dart';

class ShopTab extends StatefulWidget {

  const ShopTab({Key? key}) : super(key: key);

  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> {
  String _activeCategory = 'all'; // 'all', 'skin', 'hair', 'period', 'body', 'wellness', 'apparel'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Advanced Filtering & Sorting
  String _sortOption = 'default'; // 'default', 'price_asc', 'price_desc'
  String _filterPhase = 'all'; // 'all', 'period', 'follicular', 'ovulation', 'luteal'
  String _filterPrice = 'all'; // 'all', 'under_20', '20_50', 'over_50'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite':
      case 'heart': return Icons.favorite;
      case 'directions_walk':
      case 'walk': return Icons.directions_walk;
      case 'movie':
      case 'film': return Icons.movie;
      case 'restaurant':
      case 'mug-hot': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      case 'menu_book': return Icons.menu_book;
      case 'phonelink_erase': return Icons.phonelink_erase;
      default: return Icons.star;
    }
  }

  Widget _buildProductIllustration(String imagePath, Color accent, Color bg, {double size = 72}) {
    if (imagePath.startsWith('http')) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (imagePath.startsWith('/')) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: FileImage(File(imagePath)),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    final iconData = _mapIcon(imagePath);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Icon(iconData, color: accent, size: size),
        ),
      ),
    );
  }

  double _parsePrice(String priceStr) {
    final cleanStr = priceStr.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleanStr) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    var filteredProducts = context.read<BloomState>().productsDb.where((p) {
      final matchesCategory = _activeCategory == 'all' || p.category == _activeCategory;
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            p.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesPhase = _filterPhase == 'all' || p.phase == _filterPhase;
      
      bool matchesPrice = true;
      if (_filterPrice != 'all') {
        final priceVal = _parsePrice(p.price);
        if (_filterPrice == 'under_20') matchesPrice = priceVal < 20.0;
        else if (_filterPrice == '20_50') matchesPrice = priceVal >= 20.0 && priceVal <= 50.0;
        else if (_filterPrice == 'over_50') matchesPrice = priceVal > 50.0;
      }

      return matchesCategory && matchesSearch && matchesPhase && matchesPrice;
    }).toList();

    // Sorting
    if (_sortOption == 'price_asc') {
      filteredProducts.sort((a, b) => _parsePrice(a.price).compareTo(_parsePrice(b.price)));
    } else if (_sortOption == 'price_desc') {
      filteredProducts.sort((a, b) => _parsePrice(b.price).compareTo(_parsePrice(a.price)));
    }

    final categoryTabs = [
      {"id": "all",    "label": "All",         "icon": Icons.grid_view_rounded},
      {"id": "skin",   "label": "Skin Care",   "icon": Icons.face_retouching_natural},
      {"id": "hair",   "label": "Hair Care",   "icon": Icons.dry_cleaning},
      {"id": "period", "label": "Period Care", "icon": Icons.water_drop_rounded},
      {"id": "body",   "label": "Body & Bath", "icon": Icons.bathtub_rounded},
      {"id": "wellness","label": "Wellness",   "icon": Icons.self_improvement_rounded},
      {"id": "apparel", "label": "Apparel",    "icon": Icons.checkroom_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Pink Header Banner ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFC5C82), Color(0xFFFF8FAB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Bloom Shop ✨",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Cycle-synced picks curated for your phase",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search Bar & Filter Icon
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() => _searchQuery = val);
                          if (val.length > 2) {
                            AnalyticsService.logProductSearch(val);
                          }
                        },
                        style: const TextStyle(fontSize: 13, color: Color(0xFF2D1B14)),
                        decoration: InputDecoration(
                          hintText: "Search products…",
                          hintStyle: const TextStyle(color: Color(0xFFD0C0C0), fontSize: 13),
                          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFFFC5C82)),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFA89B94)),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _showFilterSheet(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFC5C82).withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.tune_rounded, color: Color(0xFFFC5C82), size: 22),
                          if (_sortOption != 'default' || _filterPhase != 'all' || _filterPrice != 'all')
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDDA6FE), // A soft lilac indicator
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Horizontal Category Chips ──
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categoryTabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = categoryTabs[i];
              final sel = _activeCategory == cat['id'];
              return GestureDetector(
                onTap: () => setState(() => _activeCategory = cat['id'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFFC5C82) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? const Color(0xFFFC5C82) : const Color(0xFFF0E0DA),
                      width: 1.5,
                    ),
                    boxShadow: sel ? [
                      BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3)),
                    ] : [],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cat['icon'] as IconData,
                        size: 14,
                        color: sel ? Colors.white : const Color(0xFFFC5C82),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : const Color(0xFF2D1B14),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // ── Products Grid ──
        if (state.productsLoadError != null && state.productsDb.isEmpty)
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE4EC),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.cloud_off_rounded, size: 32, color: Color(0xFFFC5C82)),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      state.productsLoadError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => state.fetchProductsFromSupabase(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (filteredProducts.isEmpty)
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 56),
                child: Column(
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE4EC),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.inventory_2_outlined, size: 32, color: Color(0xFFFC5C82)),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "No products found",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Try a different category or search term",
                      style: TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Expanded(
            child: GridView.builder(
              shrinkWrap: false,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, idx) {
                final p = filteredProducts[idx];
                final isSaved = context.read<BloomState>().savedProductIds.contains(p.name);

                // Phase → color
                Color accent = const Color(0xFFFC5C82);
                Color bg     = const Color(0xFFFFE4EC);
                if (p.phase == 'follicular') { accent = const Color(0xFFE8834A); bg = const Color(0xFFFFF0E6); }
                else if (p.phase == 'ovulation') { accent = const Color(0xFF6BCB9B); bg = const Color(0xFFE6F5EF); }
                else if (p.phase == 'luteal') { accent = const Color(0xFFB07FD4); bg = const Color(0xFFF0E6FF); }

                return GestureDetector(
                  onTap: () {
                    AnalyticsService.logProductClick(p.name, p.name);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => ProductDetailsDialog(product: p, ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFC5C82).withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                child: _buildProductIllustration(p.imagePath, accent, bg),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.brand.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Color(0xFFA89B94),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF2D1B14),
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        CurrencyUtil.localizePrice(context, p.price),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: accent,
                                        ),
                                      ),
                                      Container(
                                        width: 28, height: 28,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: accent.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2)),
                                          ],
                                        ),
                                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Save button overlay
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              context.read<BloomState>().toggleSavedProduct(p.name);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isSaved ? Icons.favorite : Icons.favorite_border,
                                color: isSaved ? const Color(0xFFFC5C82) : const Color(0xFFA89B94),
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            Widget buildChoiceOption(String label, String value, String current, Function(String) onSelect) {
              final isSelected = value == current;
              return GestureDetector(
                onTap: () => onSelect(value),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFE4EC) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFC5C82) : const Color(0xFFF0E0DA),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? const Color(0xFFFC5C82) : const Color(0xFF4A4453),
                    ),
                  ),
                ),
              );
            }

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8DEEC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Sort & Filter",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14)),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            _sortOption = 'default';
                            _filterPhase = 'all';
                            _filterPrice = 'all';
                          });
                        },
                        child: const Text(
                          "Reset",
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFA89B94)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sort Section
                          const Text("Sort By", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4A4453))),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              buildChoiceOption("Recommended", "default", _sortOption, (v) => setModalState(() => _sortOption = v)),
                              buildChoiceOption("Price: Low to High", "price_asc", _sortOption, (v) => setModalState(() => _sortOption = v)),
                              buildChoiceOption("Price: High to Low", "price_desc", _sortOption, (v) => setModalState(() => _sortOption = v)),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Phase Section
                          const Text("Cycle Phase", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4A4453))),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              buildChoiceOption("All Phases", "all", _filterPhase, (v) => setModalState(() => _filterPhase = v)),
                              buildChoiceOption("Menstrual", "period", _filterPhase, (v) => setModalState(() => _filterPhase = v)),
                              buildChoiceOption("Follicular", "follicular", _filterPhase, (v) => setModalState(() => _filterPhase = v)),
                              buildChoiceOption("Ovulation", "ovulation", _filterPhase, (v) => setModalState(() => _filterPhase = v)),
                              buildChoiceOption("Luteal", "luteal", _filterPhase, (v) => setModalState(() => _filterPhase = v)),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Price Section
                          const Text("Price Range", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4A4453))),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              buildChoiceOption("Any Price", "all", _filterPrice, (v) => setModalState(() => _filterPrice = v)),
                              buildChoiceOption("Under ${CurrencyUtil.localizePrice(context, '20')}", "under_20", _filterPrice, (v) => setModalState(() => _filterPrice = v)),
                              buildChoiceOption("${CurrencyUtil.localizePrice(context, '20')} - ${CurrencyUtil.localizePrice(context, '50')}", "20_50", _filterPrice, (v) => setModalState(() => _filterPrice = v)),
                              buildChoiceOption("Over ${CurrencyUtil.localizePrice(context, '50')}", "over_50", _filterPrice, (v) => setModalState(() => _filterPrice = v)),
                            ],
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 16),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {}); // Update the main widget
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC5C82),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Apply Filters",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}
