import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    final files = await supabase.storage.from('exercise').list();
    print('Found ${files.length} files. Showing first 10:');
    
    final response = await supabase.from('exercises').select('id, name');
    final exercises = response as List<dynamic>;

    for (var i = 0; i < 10 && i < files.length; i++) {
      final file = files[i];
      final nameParts = file.name.split('.');
      final nameWithoutExt = nameParts.length > 1 
          ? nameParts.sublist(0, nameParts.length - 1).join('.') 
          : file.name;
      
      print('File: "${file.name}" -> base name: "$nameWithoutExt"');
    }
  } catch (e) {
    print('Error: $e');
  }
}
