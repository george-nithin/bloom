import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  print('Fetching files from exercise bucket...');
  try {
    final files = await supabase.storage.from('exercise').list();
    print('Found ${files.length} files.');

    final baseUrl = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/exercise';
    
    final response = await supabase.from('exercises').select('id, name');
    final exercises = response as List<dynamic>;
    
    // Sort exercises by name length descending so 'Jump Squats' matches before 'Squats'
    exercises.sort((a, b) => b['name'].toString().length.compareTo(a['name'].toString().length));
    
    int matchCount = 0;

    for (final file in files) {
      if (file.name == '.emptyFolderPlaceholder') continue;
      
      final nameParts = file.name.split('.');
      String nameWithoutExt = nameParts.length > 1 
          ? nameParts.sublist(0, nameParts.length - 1).join('.') 
          : file.name;
          
      // Clean up the name for matching
      if (nameWithoutExt.contains('(')) {
        nameWithoutExt = nameWithoutExt.substring(0, nameWithoutExt.indexOf('('));
      }
      
      nameWithoutExt = nameWithoutExt.toLowerCase().replaceAll('-', ' ').trim();
      
      // Find matching exercise
      var match = exercises.where((e) {
        final exName = e['name'].toString().toLowerCase().trim();
        // exact match
        if (exName == nameWithoutExt) return true;
        // substring match
        if (nameWithoutExt.contains(exName)) return true;
        return false;
      }).toList();

      if (match.isNotEmpty) {
        final exerciseId = match.first['id'];
        final imageUrl = '$baseUrl/${Uri.encodeComponent(file.name)}';
        
        await supabase
            .from('exercises')
            .update({
              'image_url': imageUrl,
              'thumbnail_url': imageUrl
            })
            .eq('id', exerciseId);
            
        print('Updated: ${match.first['name']} -> $imageUrl');
        matchCount++;
      } else {
        print('Could not match file: ${file.name} (cleaned: $nameWithoutExt)');
      }
    }
    
    print('Successfully linked $matchCount images to exercises!');

  } catch (e) {
    print('Error: $e');
  }
}
