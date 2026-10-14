import 'package:supabase/supabase.dart';
void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  
  final tables = ['workouts', 'yoga_poses', 'exercises', 'insight_category', 'workout', 'yoga_pose'];
  for (final table in tables) {
    try {
      final res = await client.from(table).select('*');
      print(table + ': ' + (res as List).length.toString() + ' items');
      if ((res).length > 0) {
        print(table + ' sample: ' + res[0].toString());
      }
    } catch (e) {
      // Table probably doesn't exist
    }
  }
}
