import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final res = await supabase.from('exercises').select('name, exercise_type');
    final exercises = res as List<dynamic>;
    
    final cats = ['Strength', 'Yoga', 'Cardio', 'Pilates', 'Stretching', 'Meditation'];
    for (final cat in cats) {
      final matches = exercises.where((e) {
        final type = (e['exercise_type'] ?? 'Yoga').toString().toLowerCase();
        return type.contains(cat.toLowerCase());
      }).toList();
      print('$cat matches: ${matches.length}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
