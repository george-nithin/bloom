import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  print('Reading local JSON...');
  final file = File('assets/data/exercises.json');
  final jsonString = await file.readAsString();
  final data = jsonDecode(jsonString);
  final List<dynamic> list = data['exercises'] as List<dynamic>;

  print('Generating SQL for ${list.length} exercises...');

  final buffer = StringBuffer();
  buffer.writeln('-- Generated SQL to insert exercises into Supabase');
  buffer.writeln('INSERT INTO public.exercises (');
  buffer.writeln('  name, slug, short_description, instructions, benefits, exercise_type, difficulty, equipment, duration_seconds, target_area, muscle_groups, menstrual_phase, follicular_phase, ovulation_phase, luteal_phase, pms, period_pain, pregnancy, pcod, pcos, morning_exercise, evening_exercise, general_exercise, intensity, suitable_for_beginner, contraindications, image_url, thumbnail_url');
  buffer.writeln(') VALUES');

  for (int i = 0; i < list.length; i++) {
    final e = list[i];
    final menstrualCycleData = e['menstrualCycle'] as Map<String, dynamic>? ?? {};
    final womenWellnessTags = (e['womenWellnessTags'] as List<dynamic>? ?? []).map((t) => t.toString().toLowerCase()).toList();

    bool menstrualPhase = womenWellnessTags.contains('menstrual phase') || menstrualCycleData.containsKey('menstrual');
    bool follicularPhase = womenWellnessTags.contains('follicular phase') || menstrualCycleData.containsKey('follicular');
    bool ovulationPhase = womenWellnessTags.contains('ovulation phase') || menstrualCycleData.containsKey('ovulation');
    bool lutealPhase = womenWellnessTags.contains('luteal phase') || menstrualCycleData.containsKey('luteal');
    
    bool pms = womenWellnessTags.contains('pms');
    bool periodPain = womenWellnessTags.contains('period pain') || womenWellnessTags.contains('cramps');
    bool pregnancy = e['pregnancy'] != null && (e['pregnancy'] as Map).isNotEmpty;
    bool pcod = womenWellnessTags.contains('pcod');
    bool pcos = womenWellnessTags.contains('pcos');

    final subcat = (e['subcategory'] as String? ?? '').toLowerCase();
    bool morning = subcat == 'morning' || e['name'].toString().toLowerCase().contains('morning');
    bool evening = subcat == 'evening' || e['name'].toString().toLowerCase().contains('evening') || e['name'].toString().toLowerCase().contains('sleep');
    
    final durations = e['durationOptionsSeconds'] as List<dynamic>? ?? [600];
    int durationSecs = durations.isNotEmpty ? durations.first as int : 600;

    final muscles = e['muscleGroups'] as List<dynamic>? ?? [];
    
    String formatString(String? val) {
      if (val == null || val.isEmpty) return 'NULL';
      return "'${val.replaceAll("'", "''")}'";
    }

    String formatArray(List<String> arr) {
      if (arr.isEmpty) return "'{}'";
      final mapped = arr.map((x) => '"${x.replaceAll('"', '""')}"').join(',');
      return "'{$mapped}'";
    }

    final name = formatString(e['name']);
    final slug = formatString(e['id']);
    final desc = formatString(e['instructions']); // fallback for short_desc
    final inst = formatString(e['instructions']);
    final ben = formatString(e['benefits']);
    final exType = formatString(e['workoutType'] ?? e['category']);
    final diff = formatString((e['difficulty'] as String? ?? 'beginner').toLowerCase());
    final equip = formatString((e['equipment'] as List<dynamic>? ?? []).join(', '));
    final targetArea = formatString((e['bodyArea'] as List<dynamic>? ?? []).join(', '));
    final muscGroups = formatArray(muscles.map((m) => m.toString()).toList());
    
    final intens = formatString((e['intensity'] as String? ?? 'gentle').toLowerCase());
    final beginFr = e['beginnerFriendly'] == true;
    final contra = formatString(e['contraindications']);
    final imgUrl = formatString(e['imageUrl']);
    final thumbUrl = formatString(e['thumbnailUrl']);
    final genEx = !morning && !evening;

    buffer.write('  ($name, $slug, $desc, $inst, $ben, $exType, $diff, $equip, $durationSecs, $targetArea, $muscGroups, $menstrualPhase, $follicularPhase, $ovulationPhase, $lutealPhase, $pms, $periodPain, $pregnancy, $pcod, $pcos, $morning, $evening, $genEx, $intens, $beginFr, $contra, $imgUrl, $thumbUrl)');
    
    if (i == list.length - 1) {
      buffer.writeln('ON CONFLICT (slug) DO NOTHING;');
    } else {
      buffer.writeln(',');
    }
  }

  final outFile = File('seed_exercises.sql');
  await outFile.writeAsString(buffer.toString());
  print('SQL file generated at ${outFile.absolute.path}');
}
