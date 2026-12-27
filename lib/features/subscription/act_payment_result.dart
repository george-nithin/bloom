import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/subscription_plan.dart';
import '../../services/razorpay_service.dart';
import '../../theme/bloom_theme.dart';
import 'act_my_subscription.dart';

/// Displays the verified Razorpay payment outcome (success receipt or failure).
class PaymentResultScreen extends StatelessWidget {
  final BloomPlan plan;
  final bool isYearly;
  final RazorpayPaymentResult result;

  const PaymentResultScreen({
    super.key,
    required this.plan,
    required this.isYearly,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isSuccess = result.success;
    final amountINR = isYearly ? plan.yearlyPriceINR : plan.monthlyPriceINR;
    final renewalFormatted = result.renewalDate != null
        ? DateFormat('MMMM d, yyyy').format(result.renewalDate!)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSuccess
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFEBEE),
                ),
                child: Icon(
                  isSuccess
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  size: 56,
                  color: isSuccess
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFD32F2F),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isSuccess ? 'Payment Successful!' : 'Payment Not Completed',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isSuccess
                    ? 'Welcome to ${plan.name}. Your subscription is now active.'
                    : (result.errorMessage ??
                        'Something went wrong while processing your payment.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  height: 1.5,
                  color: BloomColors.textMuted,
                ),
              ),
              const SizedBox(height: 28),

              // Receipt card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF0E4E9)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _ReceiptRow(label: 'Plan', value: plan.name),
                    const SizedBox(height: 10),
                    _ReceiptRow(
                      label: 'Billing',
                      value: isYearly ? 'Yearly' : 'Monthly',
                    ),
                    const SizedBox(height: 10),
                    _ReceiptRow(label: 'Amount', value: '₹$amountINR'),
                    if (isSuccess && renewalFormatted != null) ...[
                      const SizedBox(height: 10),
                      _ReceiptRow(label: 'Next renewal', value: renewalFormatted),
                    ],
                    if (result.paymentId != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFF3E8EC)),
                      ),
                      _ReceiptRow(
                        label: 'Payment ID',
                        value: result.paymentId!,
                        monospace: true,
                      ),
                    ],
                    if (result.orderId != null) ...[
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Order ID',
                        value: result.orderId!,
                        monospace: true,
                      ),
                    ],
                  ],
                ),
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    if (isSuccess) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) =>
                              MySubscriptionScreen(showCelebration: true),
                        ),
                        (route) => route.isFirst,
                      );
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isSuccess ? 'View My Subscription' : 'Try Again',
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (isSuccess) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(
                    'Continue to Bloom',
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool monospace;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 13,
            color: BloomColors.textMuted,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: monospace
                ? const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textDark,
                  )
                : GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
          ),
        ),
      ],
    );
  }
}
