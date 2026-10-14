import 'package:supabase/supabase.dart';
void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  
  final photoRes = await client.from('insight_photo_card').select('*').limit(10);
  final photoItems = (photoRes as List).cast<Map<String, dynamic>>();
  for (final item in photoItems) {
    print('Photo Card ID: ' + item['id'].toString() + ', Cat ID: ' + item['category_id'].toString());
  }
}
