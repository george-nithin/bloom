import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
      final responses = await Future.wait([
        client.from('insight_category').select('*').order('order_index', ascending: true),
        client.from('community_insight').select('*').order('created_at', ascending: false).limit(20),
        client.from('insight_photo_card').select('*').order('created_at', ascending: false).limit(50),
        client.from('insight_article').select('*').order('created_at', ascending: false).limit(50),
        client.from('doctor_qna').select('*').order('created_at', ascending: false).limit(10),
      ]);
      print('Future.wait completed');
  } catch (e) {
      print('Exception in Future.wait: \$e');
  }
}
