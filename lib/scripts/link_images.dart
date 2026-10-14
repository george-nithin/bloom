import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  print('Fetching files from workout-images bucket...');
  try {
    final files = await supabase.storage.from('workout-images').list();
    print('Found ${files.length} files.');
    
    if (files.isEmpty) {
      print('Make sure you have added the SELECT policy for the workout-images bucket!');
      return;
    }

    final baseUrl = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/workout-images';
    
    // Fetch all exercises from yoga_poses to match names
    final response = await supabase.from('yoga_poses').select('id, name');
    final poses = response as List<dynamic>;
    
    int matchCount = 0;

    for (final file in files) {
      if (file.name == '.emptyFolderPlaceholder') continue;
      
      // Get filename without extension
      final nameParts = file.name.split('.');
      final nameWithoutExt = nameParts.length > 1 
          ? nameParts.sublist(0, nameParts.length - 1).join('.') 
          : file.name;
          
      // Find matching pose
      final match = poses.where((p) => 
        p['name'].toString().toLowerCase().trim() == nameWithoutExt.toLowerCase().trim()
      ).toList();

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
