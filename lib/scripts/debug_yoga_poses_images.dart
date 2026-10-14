import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final res = await supabase.from('yoga_poses').select('name, image_url').limit(5);
    for (var r in res) {
      print('${r['name']}: ${r['image_url']}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
