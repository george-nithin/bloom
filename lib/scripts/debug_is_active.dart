import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('yoga_poses').select('name, is_active').limit(5);
    print('Yoga Poses:');
    print(response);
  } catch (e) {
    print('Error: $e');
  }
}
