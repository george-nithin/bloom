// lib/features/pcos/services/assessment_engine.dart

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/assessment_result.dart';
import '../models/question.dart';
import '../repository/pcos_questions.dart';
import 'risk_calculator.dart';

/// State manager for the PCOS assessment flow
class AssessmentEngine extends ChangeNotifier {
  // Current question index in the visible chat history
  final List<Question> _history = [];
  final Map<String, List<String>> _answers = {};
  Question? _currentQuestion;
  bool _isFinished = false;
  AssessmentResult? _result;
  bool _isTyping = false;
  String? _pendingSupportiveMessage;

  late final String _saveKey;

  AssessmentEngine({String? userId}) {
    final owner = (userId != null && userId.trim().isNotEmpty)
        ? userId.trim()
        : 'local';
    _saveKey = 'pcos_assessment_save_$owner';
    _currentQuestion = PcosQuestions.first;
  }

  // ── Getters ──────────────────────────────────────────────────────────────
  List<Question> get history => List.unmodifiable(_history);
  Map<String, List<String>> get answers => Map.unmodifiable(_answers);
  Question? get currentQuestion => _currentQuestion;
  bool get isFinished => _isFinished;
  AssessmentResult? get result => _result;
  bool get isTyping => _isTyping;
  String? get pendingSupportiveMessage => _pendingSupportiveMessage;

  int get totalQuestions => PcosQuestions.questions.length;
  int get answeredCount => _history.length;
  double get progress => totalQuestions == 0 ? 0 : answeredCount / totalQuestions;

  // ── Actions ──────────────────────────────────────────────────────────────

  /// Submit answer(s) for the current question
  Future<void> submitAnswer(List<String> chosenIds) async {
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

    // Resolve next question
    final nextId = question.resolveNext(chosenIds);
    if (nextId == null) {
      _currentQuestion = null;
      _isFinished = true;
      _result = RiskCalculator.calculate(_answers);
    } else {
      _currentQuestion = PcosQuestions.getById(nextId);
      if (_currentQuestion == null) {
        _isFinished = true;
        _result = RiskCalculator.calculate(_answers);
      }
    }

    _isTyping = false;
    _pendingSupportiveMessage = null;
    notifyListeners();

    await _save();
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
      debugPrint('PCOS save error: $e');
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
        final q = PcosQuestions.getById(id);
        if (q != null) _history.add(q);
      }

      final currentId = payload['currentId'] as String?;
      _currentQuestion = currentId != null ? PcosQuestions.getById(currentId) : null;
      _isFinished = payload['isFinished'] as bool? ?? false;

      if (_isFinished) {
        _result = RiskCalculator.calculate(_answers);
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('PCOS load error: $e');
      return false;
    }
  }

  Future<void> clearProgress() async {
    _history.clear();
    _answers.clear();
    _currentQuestion = PcosQuestions.first;
    _isFinished = false;
    _result = null;
    _isTyping = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
    notifyListeners();
  }
}
