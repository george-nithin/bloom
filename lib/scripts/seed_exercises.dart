import 'dart:convert';
import 'dart:io';
import 'package:supabase/supabase.dart';

Future<void> main() async {
  // Initialize Supabase
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  print('Reading local JSON...');
  final file = File('assets/data/exercises.json');
  final jsonString = await file.readAsString();
  final data = jsonDecode(jsonString);
  final List<dynamic> list = data['exercises'] as List<dynamic>;

  print('Found ${list.length} exercises. Mapping to Supabase schema...');

  final mappedList = list.map((e) {
    // Determine cycle phases from the womenWellnessTags and menstrualCycle fields
    final menstrualCycleData = e['menstrualCycle'] as Map<String, dynamic>? ?? {};
    final womenWellnessTags = (e['womenWellnessTags'] as List<dynamic>? ?? []).map((t) => t.toString().toLowerCase()).toList();

    bool menstrualPhase = womenWellnessTags.contains('menstrual phase') || menstrualCycleData.containsKey('menstrual');
    bool follicularPhase = womenWellnessTags.contains('follicular phase') || menstrualCycleData.containsKey('follicular');
    bool ovulationPhase = womenWellnessTags.contains('ovulation phase') || menstrualCycleData.containsKey('ovulation');
    bool lutealPhase = womenWellnessTags.contains('luteal phase') || menstrualCycleData.containsKey('luteal');
    
    // Safety booleans
    bool pms = womenWellnessTags.contains('pms');
    bool periodPain = womenWellnessTags.contains('period pain') || womenWellnessTags.contains('cramps');
    
    bool pregnancy = e['pregnancy'] != null && (e['pregnancy'] as Map).isNotEmpty;
    bool pcod = womenWellnessTags.contains('pcod');
    bool pcos = womenWellnessTags.contains('pcos');

    // Time of day
    final subcat = (e['subcategory'] as String? ?? '').toLowerCase();
    bool morning = subcat == 'morning' || e['name'].toString().toLowerCase().contains('morning');
    bool evening = subcat == 'evening' || e['name'].toString().toLowerCase().contains('evening') || e['name'].toString().toLowerCase().contains('sleep');
    
    // Durations
    final durations = e['durationOptionsSeconds'] as List<dynamic>? ?? [600];
    int durationSecs = durations.isNotEmpty ? durations.first as int : 600;

    // Muslces
    final muscles = e['muscleGroups'] as List<dynamic>? ?? [];

    return {
      'id': e['id'], // using their provided string ID if the DB allows text or if it's already a UUID.
      // Note: Supabase schema says 'id uuid primary key default gen_random_uuid()'.
      // If their json uses string IDs that aren't UUIDs, the insert will fail.
      'name': e['name'] ?? '',
      'slug': e['id'], // using id as slug to avoid conflicts
      'short_description': e['instructions'] ?? '',
      'instructions': e['instructions'] ?? '',
      'benefits': e['benefits'] ?? '',
      'exercise_type': e['workoutType'] ?? e['category'] ?? '',
      'difficulty': (e['difficulty'] as String? ?? 'beginner').toLowerCase(),
      'equipment': (e['equipment'] as List<dynamic>? ?? []).join(', '),
      'duration_seconds': durationSecs,
      'target_area': (e['bodyArea'] as List<dynamic>? ?? []).join(', '),
      'muscle_groups': muscles.map((m) => m.toString()).toList(),
      
      'menstrual_phase': menstrualPhase,
      'follicular_phase': follicularPhase,
      'ovulation_phase': ovulationPhase,
      'luteal_phase': lutealPhase,
      
      'pms': pms,
      'period_pain': periodPain,
      'pregnancy': pregnancy,
      'pcod': pcod,
      'pcos': pcos,
      
      'morning_exercise': morning,
      'evening_exercise': evening,
      'general_exercise': !morning && !evening,
      
      'intensity': (e['intensity'] as String? ?? 'gentle').toLowerCase(),
      'suitable_for_beginner': e['beginnerFriendly'] == true,
      
      'contraindications': e['contraindications'] ?? '',
      
      'image_url': e['imageUrl'] ?? '',
      'thumbnail_url': e['thumbnailUrl'] ?? '',
    };
  }).toList();

  print('Inserting into Supabase...');

  // The local JSON uses IDs like "mock_1" or "ex_123" which are NOT valid UUIDs.
  // To fix this, we will let Supabase generate the UUID, but we need to remove the 'id' field
  // so it auto-generates.
  for (var mapped in mappedList) {
    mapped.remove('id'); 
  }

  try {
    // Insert in chunks to avoid payload limits
    const chunkSize = 20;
    for (var i = 0; i < mappedList.length; i += chunkSize) {
      final end = (i + chunkSize < mappedList.length) ? i + chunkSize : mappedList.length;
      final chunk = mappedList.sublist(i, end);
      
      await supabase.from('exercises').upsert(chunk, onConflict: 'slug');
      print('Inserted chunk ${i ~/ chunkSize + 1}');
    }
    
    print('Migration complete!');
  } catch (e) {
    print('Error inserting data: $e');
  }
}
