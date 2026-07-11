import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';

class SavedProductsScreen extends StatefulWidget {
  final BloomState state;

  const SavedProductsScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<SavedProductsScreen> createState() => _SavedProductsScreenState();
}

class _SavedProductsScreenState extends State<SavedProductsScreen> {

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite': return Icons.favorite;
      case 'directions_walk': return Icons.directions_walk;
      case 'movie': return Icons.movie;
      case 'restaurant': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      default: return Icons.star;
    }
  }

  Widget _buildProductIllustration(String imagePath, Color accent, Color bg, {double size = 72}) {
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

  @override
  Widget build(BuildContext context) {
    final savedProducts = widget.state.productsDb
        .where((p) => widget.state.savedProductIds.contains(p.name))
        .toList();

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Saved Products",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        centerTitle: true,
      ),
      body: savedProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFE4EC),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_border, size: 32, color: Color(0xFFFC5C82)),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "No saved products yet",
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Heart items in the shop to save them here.",
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 12, color: Color(0xFFA89B94)),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemCount: savedProducts.length,
              itemBuilder: (context, idx) {
                final p = savedProducts[idx];
                final isSaved = widget.state.savedProductIds.contains(p.name);

                // Phase → color
                Color accent = const Color(0xFFFC5C82);
                Color bg     = const Color(0xFFFFE4EC);
                if (p.phase == 'follicular') { accent = const Color(0xFFE8834A); bg = const Color(0xFFFFF0E6); }
                else if (p.phase == 'ovulation') { accent = const Color(0xFF6BCB9B); bg = const Color(0xFFE6F5EF); }
                else if (p.phase == 'luteal') { accent = const Color(0xFFB07FD4); bg = const Color(0xFFF0E6FF); }

                return GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => ProductDetailsDialog(product: p, state: widget.state),
                    ).then((_) => setState(() {}));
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
                                      fontFamily: 'Outfit',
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
                                      fontFamily: 'Outfit',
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
                                        p.price,
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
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
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              widget.state.toggleSavedProduct(p.name);
                              setState(() {}); // refresh the list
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
    );
  }
}
