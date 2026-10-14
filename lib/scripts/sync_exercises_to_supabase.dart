import 'dart:convert';
import 'dart:io';
import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://mzlrqjlcoyczztpkqikb.supabase.co',
    'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I',
  );

  print('📖 Reading local JSON...');
  final file = File('assets/data/exercises.json');
  final jsonString = await file.readAsString();
  final data = jsonDecode(jsonString);
  final List<dynamic> list = data['exercises'] as List<dynamic>;
  print('   Found ${list.length} exercises in local JSON.');

  // ── 1. Fetch existing Supabase exercises ──
  print('\n📡 Fetching existing exercises from Supabase...');
  List<dynamic> existing = [];
  try {
    final res = await supabase.from('exercises').select('id, name, slug, image_url, thumbnail_url, exercise_type');
    existing = res as List<dynamic>;
    print('   Found ${existing.length} exercises in Supabase.');
  } catch (e) {
    print('   Error fetching: $e');
  }

  // Build lookup maps
  final Map<String, Map<String, dynamic>> dbBySlug = {};
  final Map<String, Map<String, dynamic>> dbByName = {};
  for (final e in existing) {
    final slug = (e['slug'] ?? '').toString().toLowerCase();
    final name = (e['name'] ?? '').toString().toLowerCase();
    if (slug.isNotEmpty) dbBySlug[slug] = e as Map<String, dynamic>;
    if (name.isNotEmpty) dbByName[name] = e as Map<String, dynamic>;
  }

  // ── 2. Compare and identify mismatches ──
  print('\n🔍 Checking for name/category mismatches...');
  int matchCount = 0;
  int mismatchCount = 0;
  int newCount = 0;
  final List<Map<String, dynamic>> toUpdate = [];
  final List<Map<String, dynamic>> toInsert = [];

  for (final e in list) {
    final jsonId = (e['id'] ?? '').toString();
    final jsonName = (e['name'] ?? '').toString();
    final jsonCategory = e['category'] ?? e['workout_type'] ?? '';

    // Try to find in Supabase by slug (which was set to the JSON id)
    final dbEntry = dbBySlug[jsonId.toLowerCase()] ?? dbByName[jsonName.toLowerCase()];

    if (dbEntry != null) {
      matchCount++;
      final dbName = dbEntry['name'] ?? '';
      final dbType = dbEntry['exercise_type'] ?? '';
      final dbId = dbEntry['id'];

      // Check for name mismatch
      if (dbName != jsonName || dbType != jsonCategory) {
        mismatchCount++;
        print('   ⚠️  MISMATCH: DB="$dbName" ($dbType) ≠ JSON="$jsonName" ($jsonCategory)');
      }

      // Always update cycle/pregnancy/category data
      final menstrualCycle = e['menstrual_cycle'] ?? {};
      final pregnancy = e['pregnancy'] ?? {};
      final womenWellnessTags = (e['women_wellness_tags'] as List<dynamic>? ?? []).map((t) => t.toString()).toList();
      final muscles = (e['muscle_groups'] as List<dynamic>? ?? []).map((m) => m.toString()).toList();
      final durations = e['duration_options_seconds'] as List<dynamic>? ?? [600];
      int durationSecs = durations.isNotEmpty ? durations.first as int : 600;

      toUpdate.add({
        'db_id': dbId,
        'name': jsonName,
        'exercise_type': jsonCategory,
        'instructions': e['instructions'] ?? '',
        'benefits': e['benefits'] ?? '',
        'difficulty': (e['difficulty'] as String? ?? 'beginner').toLowerCase(),
        'intensity': (e['intensity'] as String? ?? 'gentle').toLowerCase(),
        'duration_seconds': durationSecs,
        'target_area': (e['body_area'] as List<dynamic>? ?? []).join(', '),
        'muscle_groups': muscles,
        'women_wellness_tags': womenWellnessTags,
        'menstrual_cycle': menstrualCycle,
        'pregnancy_data': pregnancy,
        'pregnancy': (pregnancy as Map).isNotEmpty,
        'suitable_for_beginner': e['beginner_friendly'] == true,
        'contraindications': e['contraindications'] ?? '',
      });
    } else {
      newCount++;
      print('   🆕 NEW: "$jsonName" ($jsonCategory) — not in Supabase');

      final menstrualCycle = e['menstrual_cycle'] ?? {};
      final pregnancy = e['pregnancy'] ?? {};
      final womenWellnessTags = (e['women_wellness_tags'] as List<dynamic>? ?? []).map((t) => t.toString()).toList();
      final muscles = (e['muscle_groups'] as List<dynamic>? ?? []).map((m) => m.toString()).toList();
      final durations = e['duration_options_seconds'] as List<dynamic>? ?? [600];
      int durationSecs = durations.isNotEmpty ? durations.first as int : 600;
      final subcat = (e['subcategory'] as String? ?? '').toLowerCase();
      bool morning = subcat == 'morning' || jsonName.toLowerCase().contains('morning');
      bool evening = subcat == 'evening' || jsonName.toLowerCase().contains('evening');

      toInsert.add({
        'name': jsonName,
        'slug': jsonId,
        'short_description': e['instructions'] ?? '',
        'instructions': e['instructions'] ?? '',
        'benefits': e['benefits'] ?? '',
        'exercise_type': jsonCategory,
        'difficulty': (e['difficulty'] as String? ?? 'beginner').toLowerCase(),
        'equipment': (e['equipment'] as List<dynamic>? ?? []).join(', '),
        'duration_seconds': durationSecs,
        'target_area': (e['body_area'] as List<dynamic>? ?? []).join(', '),
        'muscle_groups': muscles,
        'women_wellness_tags': womenWellnessTags,
        'menstrual_cycle': menstrualCycle,
        'pregnancy_data': pregnancy,
        'pregnancy': (pregnancy as Map).isNotEmpty,
        'menstrual_phase': menstrualCycle.containsKey('menstruation'),
        'follicular_phase': menstrualCycle.containsKey('follicular'),
        'ovulation_phase': menstrualCycle.containsKey('ovulation'),
        'luteal_phase': menstrualCycle.containsKey('luteal'),
        'morning_exercise': morning,
        'evening_exercise': evening,
        'general_exercise': !morning && !evening,
        'intensity': (e['intensity'] as String? ?? 'gentle').toLowerCase(),
        'suitable_for_beginner': e['beginner_friendly'] == true,
        'contraindications': e['contraindications'] ?? '',
        'image_url': e['image_url'] ?? '',
        'thumbnail_url': e['thumbnail_url'] ?? '',
      });
    }
  }

  print('\n📊 Summary:');
  print('   Matched: $matchCount');
  print('   Mismatched (will update): $mismatchCount');
  print('   New (will insert): $newCount');

  // ── 3. Apply updates ──
  if (toUpdate.isNotEmpty) {
    print('\n🔄 Updating ${toUpdate.length} exercises in Supabase...');
    int updated = 0;
    for (final upd in toUpdate) {
      final dbId = upd.remove('db_id');
      try {
        await supabase.from('exercises').update(upd).eq('id', dbId);
        updated++;
        if (updated % 10 == 0) print('   Updated $updated/${toUpdate.length}...');
      } catch (e) {
        print('   ❌ Error updating ${upd['name']}: $e');
      }
    }
    print('   ✅ Updated $updated exercises.');
  }

  // ── 4. Insert new exercises ──
  if (toInsert.isNotEmpty) {
    print('\n➕ Inserting ${toInsert.length} new exercises...');
    for (final ins in toInsert) {
      try {
        await supabase.from('exercises').upsert(ins, onConflict: 'slug');
        print('   ✅ Inserted: ${ins['name']}');
      } catch (e) {
        print('   ❌ Error inserting ${ins['name']}: $e');
      }
    }
  }

  // ── 5. Re-link images ──
  print('\n🖼️  Re-linking images from storage...');
  try {
    final files = await supabase.storage.from('exercise').list();
    print('   Found ${files.length} image files in storage.');

    final baseUrl = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/exercise';

    // Re-fetch all exercises after updates
    final freshRes = await supabase.from('exercises').select('id, name');
    final freshExercises = freshRes as List<dynamic>;
    // Sort by name length descending so 'Jump Squats' matches before 'Squats'
    freshExercises.sort((a, b) => b['name'].toString().length.compareTo(a['name'].toString().length));

    int imageMatchCount = 0;
    int imageNoMatch = 0;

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

      nameWithoutExt = nameWithoutExt.toLowerCase().replaceAll('-', ' ').replaceAll('_', ' ').trim();

      // Find matching exercise
      var match = freshExercises.where((e) {
        final exName = e['name'].toString().toLowerCase().trim();
        // Remove Sanskrit names for matching
        final cleanExName = exName.contains(' — ') ? exName.split(' — ')[0].trim() : exName;
        final cleanExNameSanskrit = exName.contains(' — ') ? exName.split(' — ')[1].trim() : '';

        // exact match
        if (exName == nameWithoutExt) return true;
        if (cleanExName == nameWithoutExt) return true;
        if (cleanExNameSanskrit.isNotEmpty && cleanExNameSanskrit == nameWithoutExt) return true;
        // substring match
        if (nameWithoutExt.contains(cleanExName) && cleanExName.length > 3) return true;
        if (cleanExName.contains(nameWithoutExt) && nameWithoutExt.length > 3) return true;
        return false;
      }).toList();

      if (match.isNotEmpty) {
        final exerciseId = match.first['id'];
        final imageUrl = '$baseUrl/${Uri.encodeComponent(file.name)}';

        await supabase
            .from('exercises')
            .update({'image_url': imageUrl, 'thumbnail_url': imageUrl})
            .eq('id', exerciseId);

        print('   🔗 ${match.first['name']} → ${file.name}');
        imageMatchCount++;
      } else {
        print('   ❓ No match for: ${file.name} (cleaned: $nameWithoutExt)');
        imageNoMatch++;
      }
    }

    print('\n   Images linked: $imageMatchCount, Unmatched: $imageNoMatch');
  } catch (e) {
    print('   ❌ Image linking error: $e');
  }

  print('\n✅ Sync complete!');
}
