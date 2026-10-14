import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final res = await supabase.from('exercises').select('exercise_type');
    final types = res.map((e) => e['exercise_type']).toSet();
    print('Distinct exercise types: $types');
  } catch (e) {
    print('Error: $e');
  }
}
