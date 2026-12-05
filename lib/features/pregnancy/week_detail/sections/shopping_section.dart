import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../helpers/emoji_utils.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';
import '../components/internal_components.dart';


class ShoppingSection extends StatefulWidget {
  final String title;
  final List<String> items;
  final Color color;
  final Map<String, bool> cartItems;
  const ShoppingSection({
    Key? key,
    required this.title,
    required this.items,
    required this.color,
    required this.cartItems,
  }) : super(key: key);
  @override
  State<ShoppingSection> createState() => _ShoppingSectionState();
}

class _ShoppingSectionState extends State<ShoppingSection> {
  @override
  Widget build(BuildContext context) {
    final cartCount = widget.items
        .where((i) => widget.cartItems[i] == true)
        .length;
    return SectionCard(
      title: widget.title,
      color: widget.color,
      icon: Icons.shopping_bag_rounded,
      pattern: PatternType.rings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Tap a card to add to your cart',
                  style: AppTextStyles.sf(
                    fontSize: 12,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_rounded,
                      size: 14,
                      color: widget.color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$cartCount',
                      style: AppTextStyles.sf(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: widget.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: widget.items.length,
              itemBuilder: (context, i) {
                final item = widget.items[i];
                final tileColor = palette[i % palette.length];
                final inCart = widget.cartItems[item] == true;
                final price = 4.99 + (item.hashCode.abs() % 46);
                final icon = EmojiUtils.nutrition(item);
                return ProductCard(
                  name: item,
                  price: price,
                  color: tileColor,
                  icon: icon,
                  inCart: inCart,
                  onTap: () => setState(() => widget.cartItems[item] = !inCart),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
