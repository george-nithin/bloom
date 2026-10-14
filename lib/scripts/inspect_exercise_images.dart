import 'package:supabase/supabase.dart';
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  // 1. Storage files
  final files = await supabase.storage.from('exercise').list();
  print('=== STORAGE FILES (${files.length}) ===');
  final fileNames = files.map((f) => f.name).where((n) => n != '.emptyFolderPlaceholder').toList();
  fileNames.sort();
  for (var f in fileNames) {
    print('  FILE: $f');
  }

  // 2. DB exercises
  final dbRes = await supabase.from('exercises').select('id, name, slug, image_url, exercise_type');
  final dbExercises = dbRes as List<dynamic>;
  print('\n=== DB EXERCISES (${dbExercises.length}) ===');
  int withImage = 0;
  int withoutImage = 0;
  for (var ex in dbExercises) {
    final img = (ex['image_url'] ?? '').toString();
    if (img.isNotEmpty) {
      withImage++;
    } else {
      withoutImage++;
      print('  NO IMAGE: ${ex['name']} (${ex['exercise_type']})');
    }
  }
  print('\nSummary: DB has ${dbExercises.length} exercises. With image: $withImage, Without image: $withoutImage');

  // 3. Local JSON
  final localJsonStr = await File('assets/data/exercises.json').readAsString();
  final localData = jsonDecode(localJsonStr);
  final List<dynamic> localExercises = localData['exercises'];
  print('\n=== LOCAL JSON EXERCISES (${localExercises.length}) ===');
}
