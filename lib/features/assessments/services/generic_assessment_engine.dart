// lib/features/pcos/services/assessment_engine.dart

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/assessment_result.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';

/// State manager for the PCOS assessment flow
class AssessmentEngine extends ChangeNotifier {
  final AssessmentConfig config;

  // Current question index in the visible chat history
  final List<Question> _history = [];
  final Map<String, List<String>> _answers = {};
  Question? _currentQuestion;
  bool _isFinished = false;
  AssessmentResult? _result;
  bool _isTyping = false;
  String? _pendingSupportiveMessage;

  late final String _saveKey;

  AssessmentEngine(this.config, {String? userId}) {
    final owner = (userId != null && userId.trim().isNotEmpty)
        ? userId.trim()
        : 'local';
    _saveKey = 'assessment_save_${owner}_${config.id}';
    _currentQuestion = config.firstQuestion;
  }

  // ── Getters ──────────────────────────────────────────────────────────────
  List<Question> get history => List.unmodifiable(_history);
  Map<String, List<String>> get answers => Map.unmodifiable(_answers);
  Question? get currentQuestion => _currentQuestion;
  bool get isFinished => _isFinished;
  AssessmentResult? get result => _result;
  bool get isTyping => _isTyping;
  String? get pendingSupportiveMessage => _pendingSupportiveMessage;

  int get totalQuestions => config.questions.length;
  int get answeredCount => _history.length;
  double get progress => totalQuestions == 0 ? 0 : answeredCount / totalQuestions;

  // ── Actions ──────────────────────────────────────────────────────────────

  /// Submit answer(s) for the current question
  Future<void> submitAnswer(List<String> chosenIds, {Function(AssessmentResult)? onComplete}) async {
    if (_currentQuestion == null || _isFinished) return;

    final question = _currentQuestion!;
    _answers[question.id] = chosenIds;
    _history.add(question);

    // Check for supportive message
    _pendingSupportiveMessage = null;
    if (question.supportiveMessages != null) {
      for (final id in chosenIds) {
        if (question.supportiveMessages!.containsKey(id)) {
          _pendingSupportiveMessage = question.supportiveMessages![id];
          break;
        }
      }
    }

    // Show typing indicator before next question
    _isTyping = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1400));

    final nextId = question.resolveNext(chosenIds);
    if (nextId == null) {
      _currentQuestion = null;
      _isFinished = true;
      _generateResult(onComplete);
    } else {
      _currentQuestion = config.getQuestionById(nextId);
      if (_currentQuestion == null) {
        _isFinished = true;
        _generateResult(onComplete);
      }
    }

    _isTyping = false;
    _pendingSupportiveMessage = null;
    notifyListeners();

    await _save();
  }

  void _generateResult(Function(AssessmentResult)? onComplete) {
    int totalScore = 0;
    int maxScore = 0;
    List<AssessmentAnswerRecord> answerRecords = [];

    for (var question in _history) {
      int qMax = 0;
      for (var opt in question.options) {
        if (opt.riskScore > qMax) qMax = opt.riskScore;
      }
      maxScore += qMax;

      final chosenIdsForQ = _answers[question.id] ?? [];
      for (var chosenId in chosenIdsForQ) {
        try {
          final opt = question.options.firstWhere((o) => o.id == chosenId);
          totalScore += opt.riskScore;
          String severity = 'Low';
          if (opt.riskScore >= 3) severity = 'High';
          else if (opt.riskScore >= 2) severity = 'Medium';
          
          answerRecords.add(AssessmentAnswerRecord(
            questionId: question.id,
            question: question.question,
            answer: opt.label,
            score: opt.riskScore,
            severity: severity,
          ));
        } catch (_) {}
      }
    }

    int normalizedScore = maxScore == 0 ? 0 : ((totalScore / maxScore) * 100).round();
    int resultLevel = 1; // 1 to 5
    if (normalizedScore > 80) resultLevel = 5;
    else if (normalizedScore > 60) resultLevel = 4;
    else if (normalizedScore > 40) resultLevel = 3;
    else if (normalizedScore > 20) resultLevel = 2;

    String doctorRecommendation = "Based on your answers, your reported symptoms show a low association with this condition. Continue tracking your symptoms and speak to your doctor if anything changes.";
    if (resultLevel >= 4) doctorRecommendation = "Based on your answers, you reported several symptoms commonly associated with this condition. This does not mean you have it, but we strongly recommend consulting a qualified healthcare professional.";
    else if (resultLevel == 3) doctorRecommendation = "Based on your answers, you reported some symptoms that may be associated with this condition. We recommend speaking with a healthcare professional for further evaluation.";

    _result = AssessmentResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      assessmentId: config.id,
      completedAt: DateTime.now(),
      totalScore: totalScore,
      maxScore: maxScore,
      normalizedScore: normalizedScore,
      resultLevel: resultLevel,
      summary: "Based on your responses, we've prepared a personalized overview of your symptoms.",
      doctorRecommendation: doctorRecommendation,
      disclaimer: config.disclaimerText ?? "This assessment is for informational purposes only and does not substitute professional medical advice, diagnosis, or treatment.",
      answers: answerRecords,
    );

    if (onComplete != null) {
      onComplete(_result!);
    }
  }

  void clearSupportiveMessage() {
    _pendingSupportiveMessage = null;
    notifyListeners();
  }

  // ── Persistence ──────────────────────────────────────────────────────────

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'answers': _answers,
        'historyIds': _history.map((q) => q.id).toList(),
        'currentId': _currentQuestion?.id,
        'isFinished': _isFinished,
      };
      await prefs.setString(_saveKey, jsonEncode(payload));
    } catch (e) {
      debugPrint('Assessment save error: $e');
    }
  }

  Future<bool> loadSavedProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_saveKey);
      if (raw == null) return false;

      final payload = jsonDecode(raw) as Map<String, dynamic>;
      final savedAnswers = (payload['answers'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as List).cast<String>()),
      );
      _answers.addAll(savedAnswers);

      final historyIds = (payload['historyIds'] as List).cast<String>();
      _history.clear();
      for (final id in historyIds) {
        final q = config.getQuestionById(id);
        if (q != null) _history.add(q);
      }

      final currentId = payload['currentId'] as String?;
      _currentQuestion = currentId != null ? config.getQuestionById(currentId) : null;
      _isFinished = payload['isFinished'] as bool? ?? false;

      if (_isFinished) {
        _generateResult(null);
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Assessment load error: $e');
      return false;
    }
  }

  Future<void> clearProgress() async {
    _history.clear();
    _answers.clear();
    _currentQuestion = config.firstQuestion;
    _isFinished = false;
    _result = null;
    _isTyping = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
    notifyListeners();
  }
}
