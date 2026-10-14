import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('yoga_routines').select('*').limit(5);
    print('Yoga Routines:');
    print((response as List).length);
  } catch (e) {
    print('Error: $e');
  }
}
