import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Generic method to log any event
  static Future<void> logEvent({
    required String eventType,
    String? targetId,
    String? targetName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      final userId = user?.id ?? 'anonymous';

      await _supabase.from('user_analytics').insert({
        'user_id': userId,
        'event_type': eventType,
        'target_id': targetId,
        'target_name': targetName,
        'metadata': metadata ?? {},
      });
      debugPrint('Analytics Logged: $eventType - $targetName');
    } catch (e) {
      debugPrint('Failed to log analytics event: $e');
    }
  }

  /// Log a user login with demographic data
  static Future<void> logLogin({
    required String cyclePhase,
    double? weight,
    double? height,
  }) async {
    await logEvent(
      eventType: 'login',
      metadata: {
        'cycle_phase': cyclePhase,
        if (weight != null) 'weight': weight,
        if (height != null) 'height': height,
      },
    );
  }

  /// Log an article view
  static Future<void> logArticleView(String articleId, String title) async {
    await logEvent(
      eventType: 'view_article',
      targetId: articleId,
      targetName: title,
    );
  }

  /// Log a yoga session click
  static Future<void> logYogaClick(String yogaId, String name) async {
    await logEvent(eventType: 'click_yoga', targetId: yogaId, targetName: name);
  }

  /// Log an educational guide view
  static Future<void> logGuideView(String guideId, String title) async {
    await logEvent(
      eventType: 'view_guide',
      targetId: guideId,
      targetName: title,
    );
  }

  /// Log a product search
  static Future<void> logProductSearch(String query) async {
    await logEvent(
      eventType: 'search_product',
      targetName: query,
      metadata: {'search_query': query},
    );
  }

  /// Log a product click
  static Future<void> logProductClick(
    String productId,
    String productName,
  ) async {
    await logEvent(
      eventType: 'click_product',
      targetId: productId,
      targetName: productName,
    );
  }
}
