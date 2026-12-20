import'../widgets/partner_ui_kit.dart';
import'package:flutter/material.dart';
import'package:google_fonts/google_fonts.dart';
import'../../../state/bloom_state.dart';
import'../../../models/partner_quiz_model.dart';
import'package:provider/provider.dart';
import'../../../state/partner_state.dart';

class PartnerGiftingScreen extends StatefulWidget {

  const PartnerGiftingScreen({Key? key}) : super(key: key);

  @override
  State<PartnerGiftingScreen> createState() => _PartnerGiftingScreenState();
}

class _PartnerGiftingScreenState extends State<PartnerGiftingScreen> {
  String _activeCategory ='All';
  String _searchQuery ='';
  final List<String> _categories = const ['All','Care Packages','Treats','Pamper & Spa','Comfort'];

  void _openSendGiftModal(PartnerGiftItem gift) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SendGiftBottomSheet(gift: gift),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final partnerName = context.read<BloomState>().partnerNickname;

    final filteredGifts = kPartnerGiftsCatalog.where((item) {
      final matchesCat = _activeCategory =='All'|| item.category == _activeCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: PartnerTheme.surfaceBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header Banner ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
                  decoration: const BoxDecoration(
                    gradient: PartnerTheme.heroGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -14,
                        bottom: -18,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0.22,
                            child: Image.asset(
'assets/images/partner_flat.webp',
                              height: 132,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.card_giftcard_rounded, size: 13, color: Colors.white),
                                        const SizedBox(width: 6),
                                        Text(
'GIFTING MARKETPLACE',
                                          style: GoogleFonts.roboto(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
'Surprise $partnerName',
                                style: GoogleFonts.roboto(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
'Thoughtful gifts & care packages sent straight to her',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          style: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFF1E1B2E)),
                          decoration: InputDecoration(
                            hintText:'Search chocolates, heating pads, tea...',
                            hintStyle: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFF9CA3AF)),
                            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFF9388F)),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
              ],
            ),
          ),

          // ── Category Pills ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: _categories.map((cat) {
                  final active = _activeCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _activeCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFFF9388F) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active ? const Color(0xFFF9388F) : const Color(0xFFE5E7EB),
                          ),
                          boxShadow: [
                            if (active)
                              BoxShadow(
                                color: const Color(0xFFF9388F).withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: Text(
                          cat,
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ── Product Grid ───────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.64,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final gift = filteredGifts[index];
                  return _GiftCard(
                    gift: gift,
                    onSend: () => _openSendGiftModal(gift),
                  );
                },
                childCount: filteredGifts.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  final PartnerGiftItem gift;
  final VoidCallback onSend;

  const _GiftCard({required this.gift, required this.onSend});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Illustration Box
          Container(
            width: double.infinity,
            height: 110,
            decoration: BoxDecoration(
              color: gift.bgColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(gift.icon, size: 52, color: gift.accentColor),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      gift.phaseTag,
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: gift.accentColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content Box
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gift.brand,
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    gift.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E1B2E),
                      height: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        gift.price,
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFF9388F),
                        ),
                      ),
                      GestureDetector(
                        onTap: onSend,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF9388F), Color(0xFFEC4899)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Text('', style: TextStyle(fontSize: 11)),
                              const SizedBox(width: 4),
                              Text(
'Send',
                                style: GoogleFonts.roboto(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// SEND GIFT BOTTOM SHEET
/// ─────────────────────────────────────────────────────────────────────────────
class _SendGiftBottomSheet extends StatefulWidget {
  final PartnerGiftItem gift;

  const _SendGiftBottomSheet({required this.gift});

  @override
  State<_SendGiftBottomSheet> createState() => _SendGiftBottomSheetState();
}

class _SendGiftBottomSheetState extends State<_SendGiftBottomSheet> {
  late final TextEditingController _noteController;
  final List<String> _presets = const [
'Thinking of you',
'Sending warm hugs & comfort',
'Hope this brightens your day',
'A little surprise for my favorite person',
  ];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: _presets[0]);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirmSend() async {
    setState(() => _isSending = true);
    try {
      await context.read<PartnerState>().sendPartnerGift(widget.gift, _noteController.text.trim());
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Row(
              children: [
                const Text('', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
'Gift sent live to ${context.read<BloomState>().partnerNickname}!',
                    style: GoogleFonts.roboto(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error sending gift: $e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final partnerName = context.read<BloomState>().partnerNickname;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),

          Text(
'Send Gift to $partnerName',
            style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E)),
          ),
          const SizedBox(height: 16),

          // Gift Summary Tile
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.gift.bgColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(widget.gift.icon, size: 36, color: widget.gift.accentColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.gift.name, style: GoogleFonts.roboto(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E))),
                      Text(widget.gift.brand, style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B7280))),
                    ],
                  ),
                ),
                Text(widget.gift.price, style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFFF9388F))),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text('Add a Love Note:', style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          const SizedBox(height: 10),

          // Preset Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _presets.map((preset) {
                final isSelected = _noteController.text == preset;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(preset),
                    selected: isSelected,
                    selectedColor: const Color(0xFFF3E8FF),
                    backgroundColor: const Color(0xFFF3F4F6),
                    labelStyle: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? const Color(0xFFF9388F) : const Color(0xFF4B5563),
                    ),
                    onSelected: (_) => setState(() => _noteController.text = preset),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // Note Input Field
          TextField(
            controller: _noteController,
            maxLines: 2,
            style: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFF1E1B2E)),
            decoration: InputDecoration(
              hintText:'Write a custom message...',
              hintStyle: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFF9CA3AF)),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFF9388F))),
            ),
          ),

          const SizedBox(height: 24),

          // Confirm Send Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSending ? null : _handleConfirmSend,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF9388F),
                elevation: 4,
                shadowColor: const Color(0xFFF9388F).withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              child: _isSending
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : Text('Confirm & Send Gift', style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
