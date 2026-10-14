import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('yoga_routines').select('*').limit(1);
    final row = (response as List)[0];
    print('Routines schema:');
    print(row.keys.toList());
  } catch (e) {
    print('Error: $e');
  }
}
