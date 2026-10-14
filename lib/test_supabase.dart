import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final cards = await client.from('insight_photo_card').select('*');
    print('CARDS_LENGTH: ' + cards.length.toString());
  } catch (e) {
    print('ERROR_CARDS: ' + e.toString());
  }
}
