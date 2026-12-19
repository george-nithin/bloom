import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<File> allProductionDartFiles() {
    const dirRoots = [
      'lib/features',
      'lib/state',
      'lib/services',
      'lib/widgets',
      'lib/intelligence',
      'lib/models',
      'lib/utils',
    ];
    final files = <File>[];
    for (final root in dirRoots) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          files.add(entity);
        }
      }
    }
    final mainFile = File('lib/main.dart');
    if (mainFile.existsSync()) {
      files.add(mainFile);
    }
    return files;
  }

  group('Phase 3.14 — SSOT Production Dependency Boundary Guard', () {
    test('All 6 retired legacy reproductive engine files and shadow directory are physically removed', () {
      const deletedPaths = [
        'lib/utils/fertility_utils.dart',
        'lib/features/cycle/cycle_engine.dart',
        'lib/intelligence/engines/cycle_prediction_engine.dart',
        'lib/intelligence/engines/ovulation_engine.dart',
        'lib/intelligence/engines/fertility_engine.dart',
        'lib/intelligence/engines/pregnancy_engine.dart',
        'lib/domain/reproductive/shadow',
      ];
      for (final path in deletedPaths) {
        expect(
          File(path).existsSync() || Directory(path).existsSync(),
          isFalse,
          reason: 'Retired legacy artifact must not exist: $path',
        );
      }
    });

    test('No production file imports or calls retired FertilityUtils', () {
      final violations = <String>[];
      for (final f in allProductionDartFiles()) {
        final content = f.readAsStringSync();
        if (content.contains('fertility_utils.dart') ||
            content.contains('FertilityUtils.') ||
            content.contains('FertilityUtils(')) {
          violations.add(f.path);
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Retired FertilityUtils must not be imported or called in production.',
      );
    });

    test('No production file imports or instantiates retired CycleEngine', () {
      final violations = <String>[];
      for (final f in allProductionDartFiles()) {
        final content = f.readAsStringSync();
        if (content.contains('cycle_engine.dart') ||
            content.contains('CycleEngine(')) {
          violations.add(f.path);
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Retired CycleEngine must not be imported or instantiated in production; use CalendarDayState + CycleRepository.',
      );
    });

    test('No production file imports or instantiates retired legacy intelligence reproductive engines', () {
      const retiredTokens = [
        'cycle_prediction_engine.dart',
        'ovulation_engine.dart',
        'fertility_engine.dart',
        'pregnancy_engine.dart',
        'CyclePredictionEngine',
        'OvulationEngine',
        'FertilityEngine',
        'PregnancyEngine',
      ];
      final violations = <String>[];
      for (final f in allProductionDartFiles()) {
        final content = f.readAsStringSync();
        for (final token in retiredTokens) {
          if (content.contains(token)) {
            violations.add('${f.path} -> $token');
          }
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'All production code must consume ReproductiveHealthEngine via BloomState or HealthDataSnapshot.fromBloomState.',
      );
    });

    test('No production file imports shadow-mode comparison code', () {
      final violations = <String>[];
      for (final f in allProductionDartFiles()) {
        final content = f.readAsStringSync();
        if (content.contains('domain/reproductive/shadow') ||
            content.contains('ReproductiveShadowRunner')) {
          violations.add(f.path);
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Shadow-mode comparison code has been retired and must never be imported.',
      );
    });

    test('No production file constructs HealthDataSnapshot directly outside health_data_snapshot.dart', () {
      final violations = <String>[];
      for (final f in allProductionDartFiles()) {
        final normalized = f.path.replaceAll('\\', '/');
        if (normalized == 'lib/intelligence/models/health_data_snapshot.dart') {
          continue;
        }
        final content = f.readAsStringSync();
        if (content.contains('HealthDataSnapshot(')) {
          violations.add(f.path);
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Production code must use HealthDataSnapshot.fromBloomState(state) to guarantee authoritative SSOT results.',
      );
    });
  });
}
