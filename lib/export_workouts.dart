import 'package:supabase/supabase.dart';
import 'dart:io';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  
  final res = await client.from('exercises').select('*').order('name', ascending: true);
  final exercises = (res as List).cast<Map<String, dynamic>>();
  
  String output = '# Workouts / Exercises in Database\n\n';
  output += '| Name | Type | Difficulty | Duration | Target Area | Intensity |\n';
  output += '|------|------|------------|----------|-------------|-----------|\n';
  
  for (var exercise in exercises) {
    String name = (exercise['name']?.toString() ?? '').replaceAll('\n', ' ');
    String type = (exercise['exercise_type']?.toString() ?? '').replaceAll('\n', ' ');
    String difficulty = (exercise['difficulty']?.toString() ?? '').replaceAll('\n', ' ');
    String duration = (exercise['duration_seconds']?.toString() ?? '').replaceAll('\n', ' ');
    String target = (exercise['target_area']?.toString() ?? '').replaceAll('\n', ' ');
    String intensity = (exercise['intensity']?.toString() ?? '').replaceAll('\n', ' ');
    
    output += '| ' + name + ' | ' + type + ' | ' + difficulty + ' | ' + duration + 's | ' + target + ' | ' + intensity + ' |\n';
  }
  
  File('/Users/nithin/.gemini/antigravity-ide/brain/084164fd-6a33-41d0-bc79-14087a44d672/workouts.md').writeAsStringSync(output);
  print('Exported ' + exercises.length.toString() + ' exercises.');
}
