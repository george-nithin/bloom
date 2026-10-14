import 'package:supabase/supabase.dart';
import 'dart:io';

void main() async {
  final client = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );
  
  final res = await client.from('yoga_poses').select('*');
  final poses = (res as List).cast<Map<String, dynamic>>();
  
  String output = '# Yoga Poses in Database\n\n';
  output += '| Name | Sanskrit | Category | Difficulty | Duration | Body Focus | Benefits |\n';
  output += '|------|----------|----------|------------|----------|------------|----------|\n';
  
  for (var pose in poses) {
    String name = (pose['name']?.toString() ?? '').replaceAll('\n', ' ');
    String sanskrit = (pose['sanskrit']?.toString() ?? '').replaceAll('\n', ' ');
    String category = (pose['category']?.toString() ?? '').replaceAll('\n', ' ');
    String difficulty = (pose['difficulty']?.toString() ?? '').replaceAll('\n', ' ');
    String duration = (pose['duration_seconds']?.toString() ?? '').replaceAll('\n', ' ');
    String bodyFocus = (pose['body_focus']?.toString() ?? '').replaceAll('\n', ' ');
    String benefits = (pose['benefits']?.toString() ?? '').replaceAll('\n', ' ');
    
    // truncate benefits if too long
    if (benefits.length > 50) {
      benefits = benefits.substring(0, 47) + '...';
    }
    
    output += '| ' + name + ' | ' + sanskrit + ' | ' + category + ' | ' + difficulty + ' | ' + duration + 's | ' + bodyFocus + ' | ' + benefits + ' |\n';
  }
  
  File('/Users/nithin/.gemini/antigravity-ide/brain/084164fd-6a33-41d0-bc79-14087a44d672/yoga_poses.md').writeAsStringSync(output);
  print('Exported ' + poses.length.toString() + ' poses.');
}
