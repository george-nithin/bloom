import 'package:supabase/supabase.dart';
void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  
  final responses = await Future.wait([
    client.from('insight_category').select('*').order('order_index', ascending: true),
    client.from('insight_photo_card').select('*').order('created_at', ascending: false).limit(50),
  ]);
  
  final categories = (responses[0] as List).cast<Map<String, dynamic>>();
  final photoItems = (responses[1] as List).cast<Map<String, dynamic>>();
  
  final Map<String, List<Map<String, dynamic>>> photoByCategory = {};
  for (final item in photoItems) {
    final rawCatId = item['category_id']?.toString().trim() ?? '';
    final catId = rawCatId.isEmpty ? 'uncategorised' : rawCatId;
    photoByCategory.putIfAbsent(catId, () => []).add(item);
  }
  
  final Set<String> processedCatIds = categories.map((c) => c['id'].toString()).toSet();
  
  final leftoverPhotos = [];
  for (final entry in photoByCategory.entries) {
    if (!processedCatIds.contains(entry.key)) {
      leftoverPhotos.addAll(entry.value);
    }
  }
  print('Total Photos: \${photoItems.length}');
  print('Leftover Photos Count: \${leftoverPhotos.length}');
  if (leftoverPhotos.isNotEmpty) {
     print('First leftover photo title: ${leftoverPhotos.first["title"]}');
  }
}
