import 'package:flutter/foundation.dart';
import 'bloom_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/assessments/models/assessment_result.dart';
import 'safe_change_notifier.dart';

/// Manages assessment related state.
/// Extracted from BloomState to enable selective rebuilds.
class AssessmentState extends ChangeNotifier with SafeChangeNotifier {
  BloomState? _bloomState;

  Map<String, List<AssessmentResult>> _assessmentHistory = {};

  Map<String, List<AssessmentResult>> get assessmentHistory => _assessmentHistory;

  void syncFromBloomState(
    BloomState bloomState,
    Map<String, List<AssessmentResult>> assessmentHistory,
  ) {
    _assessmentHistory = Map.from(assessmentHistory);
    _bloomState = bloomState;
    notifyListeners();
  }

  Future<void> saveAssessmentResult(AssessmentResult result) async {
    if (!_assessmentHistory.containsKey(result.assessmentId)) {
      _assessmentHistory[result.assessmentId] = [];
    }
    _assessmentHistory[result.assessmentId]!.removeWhere((r) => r.id == result.id);
    _assessmentHistory[result.assessmentId]!.insert(0, result);
    await _bloomState?.updateAssessmentHistoryFromController(_assessmentHistory);
    notifyListeners();

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.from('assessment_results').upsert({
          'id': result.id,
          'user_id': user.id,
          'assessment_id': result.assessmentId,
          'total_score': result.totalScore,
          'max_score': result.maxScore,
          'normalized_score': result.normalizedScore,
          'result_level': result.resultLevel,
          'summary': result.summary,
          'doctor_recommendation': result.doctorRecommendation,
          'disclaimer': result.disclaimer,
          'answers': result.answers.map((a) => a.toJson()).toList(),
          'timestamp': result.completedAt.toIso8601String(),
        });
      }
    } catch (e) {
      debugPrint("AssessmentResult Supabase Sync Error: $e");
    }
  }
}
