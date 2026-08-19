import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieProductsView extends StatefulWidget {

  const BestieProductsView({
    Key? key}) : super(key: key);

  @override
  State<BestieProductsView> createState() => _BestieProductsViewState();
}

class _BestieProductsViewState extends State<BestieProductsView> {
  String _selectedCategory = "Wishlist";
  Map<String, dynamic>? _selectedProduct;

  final List<String> _categories = ["Wishlist", "Shopping", "Beauty", "Food", "Fitness", "Health", "Baby"];

  final List<Map<String, dynamic>> _sharedProducts = [
    {
      "id": "1",
      "name": "Coquette Rose Hair Bow",
      "brand": "Slay Accessories",
      "price": "\$12.00",
      "category": "Wishlist",
      "note": "Girls!! Look at this cute bow 🎀",
      "user": "Nancy",
      "likes": 4,
      "likedByMe": true,
      "image": "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?q=80&w=600",
      "comments": [
        {"user": "Ashley", "text": "OMG need it now!"},
        {"user": "Sara", "text": "Matches my purse."}
      ]
    },
    {
      "id": "2",
      "name": "Centella Soothing Moisturizer",
      "brand": "Soothe Lab",
      "price": "\$18.50",
      "category": "Beauty",
      "note": "Highly recommend for period phase dryness!",
      "user": "Nithin",
      "likes": 2,
      "likedByMe": false,
      "image": "https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=600",
      "comments": []
    },
    {
      "id": "3",
      "name": "Organic Bamboo Baby Swaddle",
      "brand": "Soft & Safe",
      "price": "\$24.00",
      "category": "Baby",
      "note": "Buying this for the baby shower!",
      "user": "Ashley",
      "likes": 5,
      "likedByMe": false,
      "image": "https://images.unsplash.com/photo-1528183429752-a97d0bf99b5a?q=80&w=600",
      "comments": []
    }
  ];

  // Share Product Modal State
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _noteController = TextEditingController();
  String _shareCategory = "Wishlist";

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    if (_selectedProduct != null) {
      return _buildProductDetails(_selectedProduct!);
    }

    final filtered = _sharedProducts.where((p) => p["category"] == _selectedCategory).toList();

    return Column(
      children: [
        // Category Pills
        SizedBox(
          height: 50,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = _categories[idx];
              final isSel = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: isSel,
                onSelected: (selected) {
                  if (selected) setState(() => _selectedCategory = cat);
                },
                selectedColor: const Color(0xFFFFE4EC),
                backgroundColor: Colors.white,
                side: BorderSide(color: isSel ? BloomColors.primary : const Color(0xFFF0E0DA)),
                labelStyle: TextStyle(color: isSel ? BloomColors.primary : const Color(0xFF2D1B14), fontWeight: FontWeight.bold, fontSize: 12),
              );
            },
          ),
        ),

        // Products Grid
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Text("No products shared in $_selectedCategory yet.", style: const TextStyle(color: Color(0xFFA89B94))))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final p = filtered[idx];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedProduct = p),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFF0E0DA)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                  image: DecorationImage(image: NetworkImage(p["image"]), fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p["name"],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2D1B14)),
                                  ),
                                  Text(p["brand"], style: const TextStyle(color: Color(0xFFA89B94), fontSize: 11)),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(p["price"], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: BloomColors.primary)),
                                      Row(
                                        children: [
                                          Icon(
                                            p["likedByMe"] ? Icons.favorite : Icons.favorite_border,
                                            size: 14,
                                            color: p["likedByMe"] ? Colors.red : Colors.grey,
                                          ),
                                          const SizedBox(width: 2),
                                          Text("${p["likes"]}", style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Share Product FAB
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showShareProductModal(context),
            icon: const Icon(Icons.share_rounded),
            label: const Text("Share with Besties", style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetails(Map<String, dynamic> product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => setState(() => _selectedProduct = null),
              ),
              const SizedBox(width: 8),
              const Text("Product Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 16),

          // Main Image
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              image: DecorationImage(image: NetworkImage(product["image"]), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 20),

          // Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product["name"], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
                  Text(product["brand"], style: const TextStyle(fontSize: 14, color: Color(0xFFA89B94))),
                ],
              ),
              Text(product["price"], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: BloomColors.primary)),
            ],
          ),
          const Divider(height: 32, color: Color(0xFFF0E0DA)),

          // Shared by info
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: BloomColors.primary,
                child: Text(product["user"].substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Color(0xFF2D1B14), fontSize: 13),
                    children: [
                      TextSpan(text: product["user"], style: const TextStyle(fontWeight: FontWeight.bold)),
                      const TextSpan(text: " added notes:\n"),
                      TextSpan(text: product["note"], style: const TextStyle(color: Color(0xFFA89B94))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 32, color: Color(0xFFF0E0DA)),

          // RSVP / Save actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      product["likedByMe"] = !product["likedByMe"];
                      if (product["likedByMe"]) {
                        product["likes"]++;
                      } else {
                        product["likes"]--;
                      }
                    });
                  },
                  icon: Icon(product["likedByMe"] ? Icons.favorite : Icons.favorite_border, color: Colors.white),
                  label: Text(product["likedByMe"] ? "Reacted ❤️" : "React", style: const TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: product["likedByMe"] ? Colors.red : const Color(0xFF2D1B14),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Saved to your personal collection!")),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2D1B14),
                    side: const BorderSide(color: Color(0xFFF0E0DA)),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Save & Buy Together", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showShareProductModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Share Product", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
                  const SizedBox(height: 20),

                  // Fields
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: "Product Name"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: "Price"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(labelText: "Personal Note / Description"),
                  ),
                  const SizedBox(height: 16),

                  // Category Selector
                  const Text("Category", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _shareCategory,
                    isExpanded: true,
                    items: _categories.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => _shareCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: () {
                      final name = _nameController.text.trim();
                      if (name.isNotEmpty) {
                        setState(() {
                          _sharedProducts.add({
                            "id": DateTime.now().millisecondsSinceEpoch.toString(),
                            "name": name,
                            "brand": "Shared Brand",
                            "price": _priceController.text.trim().isEmpty ? "\$0.00" : _priceController.text.trim(),
                            "category": _shareCategory,
                            "note": _noteController.text.trim(),
                            "user": "Nithin",
                            "likes": 0,
                            "likedByMe": false,
                            "image": "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?q=80&w=600",
                            "comments": []
                          });
                        });
                        Navigator.pop(context);
                        _nameController.clear();
                        _priceController.clear();
                        _noteController.clear();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("Share to Group Feed", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
