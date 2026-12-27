import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/subscription_plan.dart';

/// Typed outcome returned after a Razorpay checkout attempt.
class RazorpayPaymentResult {
  final bool success;
  final bool cancelled;
  final String? orderId;
  final String? paymentId;
  final DateTime? renewalDate;
  final String? errorMessage;

  const RazorpayPaymentResult._({
    required this.success,
    this.cancelled = false,
    this.orderId,
    this.paymentId,
    this.renewalDate,
    this.errorMessage,
  });

  factory RazorpayPaymentResult.success({
    required String orderId,
    required String paymentId,
    required DateTime renewalDate,
  }) =>
      RazorpayPaymentResult._(
        success: true,
        orderId: orderId,
        paymentId: paymentId,
        renewalDate: renewalDate,
      );

  factory RazorpayPaymentResult.cancelled([String? message]) =>
      RazorpayPaymentResult._(
        success: false,
        cancelled: true,
        errorMessage: message ?? 'Payment was cancelled.',
      );

  factory RazorpayPaymentResult.failure(String message) =>
      RazorpayPaymentResult._(
        success: false,
        errorMessage: message,
      );
}

/// Service wrapping Razorpay native checkout with server-side order creation
/// and HMAC-SHA256 signature verification via Supabase Edge Functions.
///
/// The Razorpay Key Secret must NEVER be bundled in the Flutter app.
/// Set `RAZORPAY_KEY_ID` and `RAZORPAY_KEY_SECRET` in Supabase Edge Function
/// secrets (`supabase secrets set`).
class RazorpayService {
  /// Public publishable Key ID (fallback if server doesn't return one).
  /// Can be overridden at build time via `--dart-define=RAZORPAY_KEY_ID=...`.
  static const String _envKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_live_UGoPh5wJAwpGwN',
  );

  final Razorpay _razorpay = Razorpay();
  Completer<RazorpayPaymentResult>? _activeCompleter;
  String? _activeOrderId;

  RazorpayService() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void dispose() {
    _razorpay.clear();
  }

  /// Creates an order on Supabase, opens Razorpay checkout, and verifies the
  /// payment signature on the server before returning.
  Future<RazorpayPaymentResult> startSubscriptionCheckout({
    required BloomPlan plan,
    required bool isYearly,
    String? userEmail,
    String? userPhone,
    String? userName,
  }) async {
    if (kIsWeb) {
      return RazorpayPaymentResult.failure(
        'In-app Razorpay checkout is currently available on Android and iOS.',
      );
    }

    final supabase = Supabase.instance.client;
    if (supabase.auth.currentSession == null) {
      return RazorpayPaymentResult.failure(
        'Please sign in before purchasing a subscription.',
      );
    }

    if (_activeCompleter != null && !_activeCompleter!.isCompleted) {
      return RazorpayPaymentResult.failure(
        'A payment is already in progress. Please finish it first.',
      );
    }

    // 1. Create order server-side via Supabase Edge Function.
    final Map<String, dynamic> orderData;
    try {
      final response = await supabase.functions.invoke(
        'create-razorpay-order',
        body: {
          'tier': plan.tier.name,
          'isYearly': isYearly,
        },
      );
      if (response.status != 200 || response.data is! Map) {
        final msg = (response.data is Map && response.data['error'] != null)
            ? response.data['error'].toString()
            : 'Unable to create payment order. Please try again.';
        return RazorpayPaymentResult.failure(msg);
      }
      orderData = Map<String, dynamic>.from(response.data as Map);
    } on FunctionException catch (e) {
      debugPrint(
        '[RazorpayService] create-razorpay-order FunctionException '
        '(${e.status}): ${e.details}',
      );
      if (e.status == 404) {
        return RazorpayPaymentResult.failure(
          'Payment service is not deployed yet (404). Please deploy the '
          'create-razorpay-order Supabase Edge Function.',
        );
      }
      final details = e.details;
      final serverMsg = (details is Map && details['error'] != null)
          ? details['error'].toString()
          : (e.reasonPhrase ?? 'HTTP ${e.status}');
      return RazorpayPaymentResult.failure(
        'Could not start checkout: $serverMsg',
      );
    } catch (e) {
      debugPrint('[RazorpayService] create-razorpay-order failed: $e');
      return RazorpayPaymentResult.failure(
        'Could not start checkout. Please check your connection and try again.',
      );
    }

    final orderId = orderData['order_id'] as String?;
    final amountPaise = orderData['amount'] as int?;
    final currency = (orderData['currency'] as String?) ?? 'INR';
    final keyId = (orderData['key_id'] as String?) ?? _envKeyId;

    if (orderId == null || amountPaise == null || keyId.isEmpty) {
      return RazorpayPaymentResult.failure(
        'Invalid order details received from server.',
      );
    }

    // 2. Open Razorpay native checkout sheet.
    _activeOrderId = orderId;
    _activeCompleter = Completer<RazorpayPaymentResult>();

    final options = <String, dynamic>{
      'key': keyId,
      'order_id': orderId,
      'amount': amountPaise,
      'currency': currency,
      'name': 'Bloom',
      'description':
          '${plan.name} (${isYearly ? 'Yearly' : 'Monthly'} Subscription)',
      'theme': {'color': '#F9388F'},
      'retry': {'enabled': true, 'max_count': 2},
      'prefill': {
        if (userName != null && userName.isNotEmpty) 'name': userName,
        if (userEmail != null && userEmail.isNotEmpty) 'email': userEmail,
        if (userPhone != null && userPhone.isNotEmpty) 'contact': userPhone,
      },
      'notes': {
        'tier': plan.tier.name,
        'billing': isYearly ? 'yearly' : 'monthly',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('[RazorpayService] open failed: $e');
      _complete(RazorpayPaymentResult.failure('Failed to open Razorpay checkout.'));
    }

    return _activeCompleter!.future;
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final paymentId = response.paymentId;
    final orderId = response.orderId ?? _activeOrderId;
    final signature = response.signature;

    if (paymentId == null || orderId == null || signature == null) {
      _complete(
        RazorpayPaymentResult.failure(
          'Incomplete payment response received from Razorpay.',
        ),
      );
      return;
    }

    // 3. Verify HMAC-SHA256 signature on Supabase before activating plan.
    try {
      final verifyRes = await Supabase.instance.client.functions.invoke(
        'verify-razorpay-payment',
        body: {
          'razorpay_order_id': orderId,
          'razorpay_payment_id': paymentId,
          'razorpay_signature': signature,
        },
      );

      if (verifyRes.status != 200 || verifyRes.data is! Map) {
        final msg = (verifyRes.data is Map && verifyRes.data['error'] != null)
            ? verifyRes.data['error'].toString()
            : 'Payment verification failed. Contact support with ID: $paymentId';
        _complete(RazorpayPaymentResult.failure(msg));
        return;
      }

      final data = Map<String, dynamic>.from(verifyRes.data as Map);
      final renewalRaw = data['renewal_date'] as String?;
      final renewalDate = renewalRaw != null
          ? DateTime.parse(renewalRaw)
          : DateTime.now().add(const Duration(days: 30));

      _complete(
        RazorpayPaymentResult.success(
          orderId: orderId,
          paymentId: paymentId,
          renewalDate: renewalDate,
        ),
      );
    } on FunctionException catch (e) {
      debugPrint(
        '[RazorpayService] verify-razorpay-payment FunctionException '
        '(${e.status}): ${e.details}',
      );
      final details = e.details;
      final serverMsg = (details is Map && details['error'] != null)
          ? details['error'].toString()
          : (e.reasonPhrase ?? 'HTTP ${e.status}');
      _complete(
        RazorpayPaymentResult.failure(
          'Payment verification error ($serverMsg). Contact support with payment ID: $paymentId',
        ),
      );
    } catch (e) {
      debugPrint('[RazorpayService] verify-razorpay-payment failed: $e');
      _complete(
        RazorpayPaymentResult.failure(
          'Could not verify payment. Please contact support with payment ID: $paymentId',
        ),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final code = response.code;
    final message = response.message ?? 'Payment failed.';
    if (code == Razorpay.PAYMENT_CANCELLED) {
      _complete(RazorpayPaymentResult.cancelled('Payment was cancelled.'));
    } else {
      _complete(RazorpayPaymentResult.failure(message));
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('[RazorpayService] External wallet selected: ${response.walletName}');
  }

  void _complete(RazorpayPaymentResult result) {
    final c = _activeCompleter;
    _activeCompleter = null;
    _activeOrderId = null;
    if (c != null && !c.isCompleted) {
      c.complete(result);
    }
  }
}
