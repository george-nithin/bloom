import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('exercises').select('id, name').limit(5);
    final exercises = response as List<dynamic>;
    print('First 5 exercises from DB:');
    for (final ex in exercises) {
      print('- ${ex['name']}');
    }
    
    final files = await supabase.storage.from('workout-images').list();
    print('\nFirst 5 files from bucket:');
    for (var i = 0; i < files.length && i < 5; i++) {
      print('- ${files[i].name}');
    }

  } catch (e) {
    print('Error: $e');
  }
}
