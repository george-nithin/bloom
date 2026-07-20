import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/models/cycle.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  test('Test finish onboarding logic', () async {
    final state = BloomState();
    
    int _selectedHeightCm = 165;
    int _selectedWeightKg = 60;
    int _selectedStressLevel = 2;
    int _selectedPeriodLength = 5;
    DateTime _lastPeriodDate = DateTime.now().subtract(const Duration(days: 15));
    
    state.updateHeightWeight(_selectedHeightCm.toDouble(), _selectedWeightKg.toDouble());
    state.updateStressLevel(_selectedStressLevel);
    state.updateCyclePreferences(_selectedPeriodLength);
    
    final cycle = Cycle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startDate: _lastPeriodDate.toIso8601String().split('T')[0],
      endDate: _lastPeriodDate.add(Duration(days: _selectedPeriodLength - 1)).toIso8601String().split('T')[0],
      periodLength: _selectedPeriodLength,
      createdAt: DateTime.now().toIso8601String(),
    );
    state.addOrUpdateCycle(cycle);
    
    state.completeOnboarding();
    
    expect(state.hasCompletedOnboarding, isTrue);
  });
}
