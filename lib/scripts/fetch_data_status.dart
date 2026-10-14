import 'dart:io';
import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  final buffer = StringBuffer();
  buffer.writeln('# Current App Data Status');
  buffer.writeln('Here is a snapshot of the live data in your Supabase backend right now:\n');

  try {
    // 1. Categories
    buffer.writeln('## 1. Yoga & Workout Categories (`yoga_categories`)');
    final catsRes = await supabase.from('yoga_categories').select('*');
    final cats = catsRes as List<dynamic>;
    if (cats.isEmpty) {
      buffer.writeln('**⚠️ EMPTY**: The SQL script has not been successfully executed yet or no categories exist.');
    } else {
      for (final c in cats) {
        buffer.writeln('- **${c['title']}** (${c['id']}) - ${c['illustration']}');
      }
    }
    buffer.writeln();

    // 2. Exercises with images
    buffer.writeln('## 2. Workouts/Exercises (`exercises`)');
    final exRes = await supabase.from('exercises').select('*').not('image_url', 'is', null);
    final exs = exRes as List<dynamic>;
    buffer.writeln('**Total Exercises WITH Images: ${exs.length}**');
    buffer.writeln('Here are 10 examples:');
    for (var i = 0; i < 10 && i < exs.length; i++) {
      final e = exs[i];
      buffer.writeln('- **${e['name']}** (Type: ${e['exercise_type']}) - [Image](${e['image_url']})');
    }
    buffer.writeln();

    // 3. Yoga Poses with images
    buffer.writeln('## 3. Yoga Poses (`yoga_poses`)');
    final poseRes = await supabase.from('yoga_poses').select('*').not('image_url', 'is', null);
    final poses = poseRes as List<dynamic>;
    buffer.writeln('**Total Yoga Poses WITH Images: ${poses.length}**');
    buffer.writeln('Here are 10 examples:');
    for (var i = 0; i < 10 && i < poses.length; i++) {
      final p = poses[i];
      buffer.writeln('- **${p['name']}** - [Image](${p['image_url']})');
    }
    buffer.writeln();

    // 4. Challenges
    buffer.writeln('## 4. Weekly Challenges (`yoga_weekly_challenges`)');
    final challRes = await supabase.from('yoga_weekly_challenges').select('*');
    final chall = challRes as List<dynamic>;
    if (chall.isEmpty) {
      buffer.writeln('**⚠️ EMPTY**: The SQL script has not been successfully executed yet.');
    } else {
      buffer.writeln('**Total Challenge Days: ${chall.length}**');
      for (var i = 0; i < 5 && i < chall.length; i++) {
        final c = chall[i];
        buffer.writeln('- Week ${c['week_number']} Day ${c['day_number']}: **${c['title']}**');
      }
    }

  } catch (e) {
    buffer.writeln('**Error fetching data**: $e');
  }

  File('/Users/nithin/.gemini/antigravity-ide/brain/9db3d622-1e50-4224-828f-7eb5a2c73597/current_data_status.md').writeAsStringSync(buffer.toString());
}
