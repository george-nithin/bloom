import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/subscription_plan.dart';
import '../../services/razorpay_service.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_payment_result.dart';

const Color _kPink = BloomColors.primary;
const Color _kPinkSoft = Color(0xFFFFF0F5);
const Color _kPinkBorder = Color(0xFFFFD6E4);
const Color _kRazorpayBlue = Color(0xFF072654);

/// Shows the Bloom order summary & Razorpay checkout bottom sheet.
/// Returns `true` when payment was completed and verified server-side.
Future<bool> showRazorpayCheckoutSheet(
  BuildContext context, {
  required BloomPlan plan,
  required bool isYearly,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => RazorpayCheckoutSheet(plan: plan, isYearly: isYearly),
  );
  return result ?? false;
}

class RazorpayCheckoutSheet extends StatefulWidget {
  final BloomPlan plan;
  final bool isYearly;

  const RazorpayCheckoutSheet({
    super.key,
    required this.plan,
    required this.isYearly,
  });

  @override
  State<RazorpayCheckoutSheet> createState() => _RazorpayCheckoutSheetState();
}

class _RazorpayCheckoutSheetState extends State<RazorpayCheckoutSheet> {
  final RazorpayService _razorpayService = RazorpayService();
  late bool _isYearly = widget.isYearly;
  bool _isProcessing = false;
  String? _inlineError;

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  int get _amountINR =>
      _isYearly ? widget.plan.yearlyPriceINR : widget.plan.monthlyPriceINR;

  int get _savingsPercent {
    final yearlyTotal = widget.plan.yearlyPriceINR;
    final monthlyYearTotal = widget.plan.monthlyPriceINR * 12;
    if (monthlyYearTotal <= 0) return 0;
    return ((1 - yearlyTotal / monthlyYearTotal) * 100).round();
  }

  Future<void> _onPayNow() async {
    if (_isProcessing) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _isProcessing = true;
      _inlineError = null;
    });

    final bloom = context.read<BloomState>();
    final user = bloom.currentUser;

    final result = await _razorpayService.startSubscriptionCheckout(
      plan: widget.plan,
      isYearly: _isYearly,
      userEmail: user?.email,
      userName: bloom.name.isNotEmpty ? bloom.name : null,
    );

    if (!mounted) return;

    if (result.success) {
      await bloom.purchasePlan(
        widget.plan.tier,
        isYearly: _isYearly,
        razorpayPaymentId: result.paymentId,
        razorpayOrderId: result.orderId,
        renewalDate: result.renewalDate,
      );
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop(true);
      nav.push(
        MaterialPageRoute(
          builder: (_) => PaymentResultScreen(
            plan: widget.plan,
            isYearly: _isYearly,
            result: result,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = false;
      _inlineError = result.cancelled ? null : result.errorMessage;
    });

    if (!result.cancelled && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentResultScreen(
            plan: widget.plan,
            isYearly: _isYearly,
            result: result,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final plan = widget.plan;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: plan.gradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          plan.emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Checkout Summary',
                              style: GoogleFonts.roboto(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                            Text(
                              '${plan.name} • ${_isYearly ? 'Yearly' : 'Monthly'}',
                              style: GoogleFonts.roboto(
                                fontSize: 13,
                                color: BloomColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _isProcessing
                            ? null
                            : () => Navigator.of(context).pop(false),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: BloomColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Billing cycle toggle
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F2F4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _CyclePill(
                          label: 'Monthly',
                          price: '₹${plan.monthlyPriceINR}/mo',
                          selected: !_isYearly,
                          enabled: !_isProcessing,
                          onTap: () => setState(() => _isYearly = false),
                        ),
                        _CyclePill(
                          label: 'Yearly',
                          price: '₹${(plan.yearlyPriceINR / 12).round()}/mo',
                          badge: _savingsPercent > 0
                              ? 'Save $_savingsPercent%'
                              : null,
                          selected: _isYearly,
                          enabled: !_isProcessing,
                          onTap: () => setState(() => _isYearly = true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Order breakdown card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _kPinkSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _kPinkBorder),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: '${plan.name} (${_isYearly ? '12 months' : '1 month'})',
                          value: '₹$_amountINR',
                        ),
                        const SizedBox(height: 8),
                        _SummaryRow(
                          label: 'Taxes & charges',
                          value: 'Included',
                          valueColor: const Color(0xFF2E7D32),
                        ),
                        if (_isYearly && _savingsPercent > 0) ...[
                          const SizedBox(height: 8),
                          _SummaryRow(
                            label: 'Yearly savings',
                            value:
                                '-₹${plan.monthlyPriceINR * 12 - plan.yearlyPriceINR}',
                            valueColor: _kPink,
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: _kPinkBorder),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total payable',
                              style: GoogleFonts.roboto(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                            Text(
                              '₹$_amountINR',
                              style: GoogleFonts.roboto(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Payment methods supported via Razorpay
                  Text(
                    'ACCEPTED PAYMENT METHODS',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: BloomColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _MethodChip(icon: Icons.qr_code_2_rounded, label: 'UPI / GPay / PhonePe'),
                      _MethodChip(icon: Icons.credit_card_rounded, label: 'Cards'),
                      _MethodChip(icon: Icons.account_balance_rounded, label: 'Netbanking'),
                      _MethodChip(icon: Icons.account_balance_wallet_rounded, label: 'Wallets'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Razorpay trust badge
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F6FB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCE5F2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: _kRazorpayBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '256-bit SSL secured checkout powered by Razorpay',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _kRazorpayBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_inlineError != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFCDD2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFD32F2F),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _inlineError!,
                              style: GoogleFonts.roboto(
                                fontSize: 12.5,
                                color: const Color(0xFFB71C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Sticky Pay CTA
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _onPayNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPink,
                      disabledBackgroundColor: _kPink.withValues(alpha: 0.6),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: _kPink.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.verified_user_rounded, size: 19),
                              const SizedBox(width: 8),
                              Text(
                                'Pay ₹$_amountINR with Razorpay',
                                style: GoogleFonts.roboto(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'By paying, you agree to Bloom’s Terms of Service & Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    color: BloomColors.textMuted,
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

class _CyclePill extends StatelessWidget {
  final String label;
  final String price;
  final String? badge;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _CyclePill({
    required this.label,
    required this.price,
    this.badge,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? _kPink : BloomColors.textDark,
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: _kPink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge!,
                        style: GoogleFonts.roboto(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                price,
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  color: BloomColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: BloomColors.textDark.withValues(alpha: 0.8),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? BloomColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MethodChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F6F7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFECE4E7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: BloomColors.textDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
