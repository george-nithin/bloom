import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/hydration_models.dart';
import 'hydration_repository.dart';
import 'hydration_engine.dart';
import '../../../state/safe_change_notifier.dart';

class HydrationState extends ChangeNotifier with SafeChangeNotifier {
  final HydrationRepository _repository;
  
  late HydrationSettings _settings;
  late DailyHydration _today;
  
  // Dependencies for smart goal calculation
  String? _currentPhase;
  bool _isPregnant = false;
  int _pregnancyWeek = 0;
  int _exerciseMinutes = 0;
  List<String> _symptoms = [];

  HydrationState(this._repository) {
    _init();
  }

  void _init() {
    _settings = _repository.getSettings();
    _loadToday();
  }

  HydrationSettings get settings => _settings;
  DailyHydration get today => _today;

  void updateContext({
    String? phase,
    bool isPregnant = false,
    int pregnancyWeek = 0,
    int? exerciseMinutes,
    List<String>? symptoms,
  }) {
    bool changed = false;
    if (phase != null && phase != _currentPhase) { _currentPhase = phase; changed = true; }
    if (isPregnant != _isPregnant) { _isPregnant = isPregnant; changed = true; }
    if (pregnancyWeek != _pregnancyWeek) { _pregnancyWeek = pregnancyWeek; changed = true; }
    if (exerciseMinutes != null && exerciseMinutes != _exerciseMinutes) { _exerciseMinutes = exerciseMinutes; changed = true; }
    if (symptoms != null) { _symptoms = symptoms; changed = true; }

    if (changed) {
      _recalculateGoal();
    }
  }

  void _loadToday() {
    final now = DateTime.now();
    DailyHydration? saved = _repository.getDailyHydration(now);
    
    if (saved != null) {
      _today = saved;
    } else {
      _today = HydrationEngine.calculateRecommendedGoal(
        date: now,
        settings: _settings,
        entries: [],
        currentPhase: _currentPhase,
        isPregnant: _isPregnant,
        pregnancyWeek: _pregnancyWeek,
        exerciseMinutes: _exerciseMinutes,
        symptoms: _symptoms,
      );
      _repository.saveDailyHydration(_today);
    }
    notifyListeners();
  }

  void _recalculateGoal() {
    // Only recalculate for today, preserving entries
    _today = HydrationEngine.calculateRecommendedGoal(
      date: _today.date,
      settings: _settings,
      entries: _today.entries,
      currentPhase: _currentPhase,
      isPregnant: _isPregnant,
      pregnancyWeek: _pregnancyWeek,
      exerciseMinutes: _exerciseMinutes,
      symptoms: _symptoms,
    );
    _repository.saveDailyHydration(_today);
    notifyListeners();
  }

  void addDrink(int amountMl, {String source = 'manual', String? note}) {
    final entry = HydrationEntry(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      amountMl: amountMl,
      source: source,
      note: note,
    );
    
    final updatedEntries = List<HydrationEntry>.from(_today.entries)..add(entry);
    
    _today = HydrationEngine.calculateRecommendedGoal(
      date: _today.date,
      settings: _settings,
      entries: updatedEntries,
      currentPhase: _currentPhase,
      isPregnant: _isPregnant, pregnancyWeek: _pregnancyWeek,
      exerciseMinutes: _exerciseMinutes,
      symptoms: _symptoms,
    );
    
    _repository.saveDailyHydration(_today);
    notifyListeners();
  }
  
  void deleteDrink(String id) {
    final updatedEntries = _today.entries.where((e) => e.id != id).toList();
    _today = HydrationEngine.calculateRecommendedGoal(
      date: _today.date,
      settings: _settings,
      entries: updatedEntries,
      currentPhase: _currentPhase,
      isPregnant: _isPregnant, pregnancyWeek: _pregnancyWeek,
      exerciseMinutes: _exerciseMinutes,
      symptoms: _symptoms,
    );
    
    _repository.saveDailyHydration(_today);
    notifyListeners();
  }

  void resetToday() {
    _today = HydrationEngine.calculateRecommendedGoal(
      date: _today.date,
      settings: _settings,
      entries: [],
      currentPhase: _currentPhase,
      isPregnant: _isPregnant, pregnancyWeek: _pregnancyWeek,
      exerciseMinutes: _exerciseMinutes,
      symptoms: _symptoms,
    );
    _repository.saveDailyHydration(_today);
    notifyListeners();
  }

  void updateSettings(HydrationSettings newSettings) {
    _settings = newSettings;
    _repository.saveSettings(_settings);
    _recalculateGoal();
  }
}
