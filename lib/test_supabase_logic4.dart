import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  final photoRes = await client.from('insight_photo_card').select('*');
  
  final photoItems = (photoRes as List).cast<Map<String, dynamic>>();
  final Map<String, List<Map<String, dynamic>>> photoByCategory = {};
  for (final item in photoItems) {
    final rawCatId = item['category_id']?.toString().trim() ?? '';
    final catId = rawCatId.isEmpty ? 'uncategorised' : rawCatId;
    photoByCategory.putIfAbsent(catId, () => []).add(item);
  }
  
  final catRes = await client.from('insight_category').select('*');
  final catItems = (catRes as List).cast<Map<String, dynamic>>();
  
  final Set<String> processedCatIds = catItems.map((c) => c['id'].toString()).toSet();
  
  final List<Map<String, dynamic>> leftoverPhotos = [];
  for (final entry in photoByCategory.entries) {
    if (!processedCatIds.contains(entry.key)) {
      leftoverPhotos.addAll(entry.value);
    }
  }
  
  print('Leftover Photos Count: \${leftoverPhotos.length}');
}
