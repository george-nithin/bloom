import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final response = await supabase.from('exercises').select('name');
    final exercises = response as List<dynamic>;
    print('Total exercises in DB: ${exercises.length}');
    
    print('Some examples:');
    for (var i = 0; i < 10 && i < exercises.length; i++) {
      print('- ${exercises[i]['name']}');
    }
    
    // Also try checking if 'boat pose' or 'camel pose' is there but with different casing or part of string
    final boat = exercises.where((e) => e['name'].toString().toLowerCase().contains('boat'));
    print('Matches for boat: ${boat.length}');
    final camel = exercises.where((e) => e['name'].toString().toLowerCase().contains('camel'));
    print('Matches for camel: ${camel.length}');

  } catch (e) {
    print('Error: $e');
  }
}
