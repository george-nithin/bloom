import 'package:supabase/supabase.dart';
import 'dart:convert';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('yoga_routines').select('*').limit(2);
    print(jsonEncode(response));
    
    final ch = await supabase.from('yoga_weekly_challenges').select('*').limit(2);
    print('challenges: ${jsonEncode(ch)}');
  } catch (e) {
    print('Error: $e');
  }
}
