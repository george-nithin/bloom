import 'package:supabase/supabase.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final res = await supabase.from('exercises').select();
    print('Fetched ${res.length} exercises from Supabase');
    
    // Test mapping one
    if (res.isNotEmpty) {
      final e = res.first;
      print('First exercise: $e');
      
      final eq = ((e['equipment'] as String?) ?? '').split(',').map((s) => s.trim()).toList();
      print('Parsed equipment: $eq');
      
      final mg = (e['muscle_groups'] as List<dynamic>? ?? []).map((m) => m.toString()).toList();
      print('Parsed muscle groups: $mg');
    }
  } catch (e, st) {
    print('Error: $e');
    print(st);
  }
}
