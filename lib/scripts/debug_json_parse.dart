import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final res = await supabase.from('exercises').select();
    print('Fetched ${res.length} from exercises.');
    
    for (var e in res.take(5)) {
      try {
        final category = e['exercise_type'] ?? 'Yoga';
        final dur = e['duration_seconds'] ?? 600;
        final eq = ((e['equipment'] as String?) ?? '').split(',').map((s) => s.trim()).toList();
        final mg = (e['muscle_groups'] as List<dynamic>? ?? []).map((m) => m.toString()).toList();
        print('Parsed ${e['name']} OK');
      } catch (err) {
        print('Error parsing ${e['name']}: $err');
      }
    }
  } catch (e) {
    print('Network Error: $e');
  }
}
