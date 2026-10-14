import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  final photoRes = await client.from('insight_photo_card').select('*');
  
  final photoItems = (photoRes as List).cast<Map<String, dynamic>>();
  final Set<String> photoCatIds = {};
  for (final item in photoItems) {
    photoCatIds.add(item['category_id']?.toString() ?? 'null');
  }
  
  print('Photo Card Category IDs: \$photoCatIds');
  
  final catRes = await client.from('insight_category').select('*');
  final catItems = (catRes as List).cast<Map<String, dynamic>>();
  final Set<String> catIds = {};
  for (final item in catItems) {
    catIds.add(item['id']?.toString() ?? 'null');
  }
  
  print('Category IDs: \$catIds');
  
  final intersection = photoCatIds.intersection(catIds);
  print('Intersection: \$intersection');
}
