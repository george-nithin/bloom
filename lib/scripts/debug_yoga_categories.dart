import 'package:supabase/supabase.dart';
import 'dart:convert';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final catRes = await supabase.from('yoga_categories').select('*');
    print('categories: ${jsonEncode(catRes)}');
  } catch (e) {
    print('Error: $e');
  }
}
