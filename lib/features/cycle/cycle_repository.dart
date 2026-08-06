import '../../state/bloom_state.dart';
import '../../models/cycle.dart';
import 'cycle_engine.dart';
import '../../utils/cycle_validator.dart';

class CycleRepository {
  final BloomState state;
  late CycleEngine engine;

  CycleRepository(this.state) {
    _initEngine();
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

  /// Rebuilds the engine when the state updates.
  void refresh() {
    _initEngine();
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
