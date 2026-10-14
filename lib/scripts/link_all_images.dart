import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  try {
    print('--- Linking Yoga Poses from workout-images bucket ---');
    final yogaFiles = await supabase.storage.from('workout-images').list();
    final yogaBaseUrl = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/workout-images';
    
    final posesRes = await supabase.from('yoga_poses').select('id, name');
    final poses = posesRes as List<dynamic>;
    poses.sort((a, b) => b['name'].toString().length.compareTo(a['name'].toString().length));
    
    int poseMatchCount = 0;
    for (final file in yogaFiles) {
      if (file.name == '.emptyFolderPlaceholder') continue;
      
      final nameParts = file.name.split('.');
      String nameWithoutExt = nameParts.length > 1 ? nameParts.sublist(0, nameParts.length - 1).join('.') : file.name;
      
      // Clean for matching
      String cleanName = nameWithoutExt.toLowerCase().replaceAll('-', ' ').trim();
      if (cleanName.contains('(')) cleanName = cleanName.substring(0, cleanName.indexOf('(')).trim();
      
      var match = poses.where((p) {
        final pName = p['name'].toString().toLowerCase().trim();
        return pName == cleanName || cleanName.contains(pName);
      }).toList();

      if (match.isNotEmpty) {
        final poseId = match.first['id'];
        final imageUrl = '$yogaBaseUrl/${Uri.encodeComponent(file.name)}';
        
        await supabase.from('yoga_poses').update({'image_url': imageUrl}).eq('id', poseId);
        poseMatchCount++;
        print('Yoga Updated: ${match.first['name']} -> $imageUrl');
      }
    }
    print('Successfully linked $poseMatchCount images to yoga poses!');


    print('\n--- Linking Exercises from exercise bucket ---');
    final exerciseFiles = await supabase.storage.from('exercise').list();
    final exBaseUrl = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/exercise';
    
    final exRes = await supabase.from('exercises').select('id, name');
    final exercises = exRes as List<dynamic>;
    exercises.sort((a, b) => b['name'].toString().length.compareTo(a['name'].toString().length));
    
    int exMatchCount = 0;
    for (final file in exerciseFiles) {
      if (file.name == '.emptyFolderPlaceholder') continue;
      
      final nameParts = file.name.split('.');
      String nameWithoutExt = nameParts.length > 1 ? nameParts.sublist(0, nameParts.length - 1).join('.') : file.name;
      
      String cleanName = nameWithoutExt.toLowerCase().replaceAll('-', ' ').trim();
      if (cleanName.contains('(')) cleanName = cleanName.substring(0, cleanName.indexOf('(')).trim();
      
      var match = exercises.where((e) {
        final eName = e['name'].toString().toLowerCase().trim();
        return eName == cleanName || cleanName.contains(eName);
      }).toList();

      if (match.isNotEmpty) {
        final exId = match.first['id'];
        final imageUrl = '$exBaseUrl/${Uri.encodeComponent(file.name)}';
        
        await supabase.from('exercises').update({'image_url': imageUrl, 'thumbnail_url': imageUrl}).eq('id', exId);
        exMatchCount++;
        print('Exercise Updated: ${match.first['name']} -> $imageUrl');
      }
    }
    print('Successfully linked $exMatchCount images to exercises!');

  } catch (e) {
    print('Error: $e');
  }
}
