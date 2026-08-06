import '../../state/bloom_state.dart';
import '../../models/cycle.dart';
import 'cycle_engine.dart';
import '../../utils/cycle_validator.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';

class CycleRepository {
  final BloomState state;
  late CycleEngine engine;
  late HealthIntelligenceService intelligenceService;

  CycleRepository(this.state) {
    _initEngine();
    _initIntelligence();
  }

  void _initEngine() {
    engine = CycleEngine(
      cycles: state.cycles,
      logs: state.dailyLogs.values.toList(),
      events: state.events,
      averageCycleLength: state.cyLen > 0 ? state.cyLen : 28,
      averagePeriodLength: state.pLen > 0 ? state.pLen : 5,
      isPregnancyMode: state.isPregnant,
    );
  }

  void _initIntelligence() {
    final snapshot = HealthDataSnapshot(
      cycles: state.cycles,
      averageCycleLength: state.cyLen > 0 ? state.cyLen : 28,
      averagePeriodLength: state.pLen > 0 ? state.pLen : 5,
      dailyLogs: state.dailyLogs,
      moodLogs: state.moods,
      events: state.events,
      userAge: state.age,
      height: state.height,
      weight: state.weight,
      stressLevel: state.stressLevel,
      dob: state.dob,
      isPregnant: state.isPregnant,
      pregnancyStartDate: state.pregnancyStartDate,
      isPostpartum: state.isPostpartum,
      postpartumStartDate: state.postpartumStartDate,
      tryingToConceive: state.tryingToConceive,
      createdAt: DateTime.now(),
    );
    intelligenceService = HealthIntelligenceService.fromSnapshot(snapshot);

    // ── Inject smart prediction dates into the calendar engine ──────────
    // CyclePredictionEngine uses weighted moving average with recency bias;
    // OvulationEngine uses BBT + mucus + symptom signals. Both are strictly
    // better than the simple averageCycleLength arithmetic. We write the
    // overrides after both engine and intelligence are initialised so the
    // cache is rebuilt with the smarter dates.
    final pred = intelligenceService.cyclePrediction;
    final ovul = intelligenceService.ovulationPrediction;
    if (pred != null) {
      engine.smartNextPeriodStart = pred.predictedStartDate;
    }
    if (ovul != null) {
      engine.smartOvulationDay = ovul.peakDay;
    }
    // Rebuild caches now that overrides are set so the calendar reflects them.
    if (pred != null || ovul != null) {
      engine.rebuildPredictions();
    }
  }

  /// Rebuilds the engine and intelligence service when the state updates.
  void refresh() {
    _initEngine();
    _initIntelligence();
  }

  /// Retrieves the pre-calculated day state.
  CalendarDayState getDayState(DateTime date) {
    return engine.getDayState(date);
  }

  /// Validates and adds a new cycle to the state.
  void addCycle(Cycle cycle) {
    CycleValidator.validateCycle(cycle, state.cycles);
    // You would call state method to add cycle here
    // state.addCycle(cycle);
    refresh();
  }

  /// Updates an existing cycle.
  void updateCycle(Cycle cycle) {
    CycleValidator.validateCycle(cycle, state.cycles, currentCycleIdToIgnore: cycle.id);
    // You would call state method to update cycle here
    // state.updateCycle(cycle);
    refresh();
  }
}

