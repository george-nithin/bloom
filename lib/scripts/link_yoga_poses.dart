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
    
    final response = await supabase.from('yoga_poses').select('id, name');
    final poses = response as List<dynamic>;
    
    // Sort poses by name length descending to match longest first
    poses.sort((a, b) => b['name'].toString().length.compareTo(a['name'].toString().length));
    
    int matchCount = 0;

    for (final file in files) {
      if (file.name == '.emptyFolderPlaceholder') continue;
      
      final nameParts = file.name.split('.');
      String nameWithoutExt = nameParts.length > 1 
          ? nameParts.sublist(0, nameParts.length - 1).join('.') 
          : file.name;
          
      if (nameWithoutExt.contains('(')) {
        nameWithoutExt = nameWithoutExt.substring(0, nameWithoutExt.indexOf('('));
      }
      
      nameWithoutExt = nameWithoutExt.toLowerCase().replaceAll('-', ' ').trim();
      
      var match = poses.where((p) {
        final pName = p['name'].toString().toLowerCase().trim();
        if (pName == nameWithoutExt) return true;
        if (nameWithoutExt.contains(pName)) return true;
        return false;
      }).toList();

      if (match.isNotEmpty) {
        final poseId = match.first['id'];
        final imageUrl = '$baseUrl/${Uri.encodeComponent(file.name)}';
        
        await supabase
            .from('yoga_poses')
            .update({
              'image_url': imageUrl,
            })
            .eq('id', poseId);
            
        print('Updated: ${match.first['name']} -> $imageUrl');
        matchCount++;
      }
    }
    
    print('Successfully linked $matchCount images to yoga poses!');

  } catch (e) {
    print('Error: $e');
  }
}
