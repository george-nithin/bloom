import 'package:flutter/foundation.dart';
import 'bloom_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/journal_entry.dart';
import 'safe_change_notifier.dart';

/// Manages journal related state.
/// Extracted from BloomState to enable selective rebuilds.
class JournalState extends ChangeNotifier with SafeChangeNotifier {
  BloomState? _bloomState;

  List<JournalEntry> _journal = [];
  String _journalThemeId = 'coquette';
  String? _journalBgImage;

  List<JournalEntry> get journal => _journal;
  String get journalThemeId => _journalThemeId;
  String? get journalBgImage => _journalBgImage;

  void syncFromBloomState(
    BloomState bloomState,
    List<JournalEntry> journal,
    String journalThemeId,
    String? journalBgImage,
  ) {
    _journal = List.from(journal);
    _journalThemeId = journalThemeId;
    _journalBgImage = journalBgImage;
    _bloomState = bloomState;
    notifyListeners();
  }

  Future<void> addJournalEntryV2(JournalEntry entry) async {
    final idx = _journal.indexWhere((j) => j.id == entry.id);
    if (idx != -1) {
      _journal[idx] = entry;
    } else {
      _journal.add(entry);
    }
    _journal.sort((a, b) => b.date.compareTo(a.date));
    await _bloomState?.persistLocalState();
    notifyListeners();

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.from('journals').upsert({
          'id': entry.id,
          'user_id': user.id,
          'log_date': entry.date,
          'title': entry.title,
          'description': entry.desc,
          'emotion': entry.mood,
          'photo_urls': entry.photo_urls,
          'voice_note_url': entry.voice_note_url,
          'tags': entry.tags,
          'weather': entry.weather,
          'location': entry.location,
        });
      }
    } catch (e) {
      debugPrint("Journal Supabase Sync Error: $e");
    }
  }

  Future<void> deleteJournalEntryV2(String id) async {
    _journal.removeWhere((j) => j.id == id);
    await _bloomState?.persistLocalState();
    notifyListeners();

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client
            .from('journals')
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
      }
    } catch (e) {
      debugPrint("Journal Supabase Delete Error: $e");
    }
  }

  void updateJournalTheme(String themeId, String? bgImage) {
    _journalThemeId = themeId;
    _journalBgImage = bgImage;
    _bloomState?.updateJournalThemeFromController(themeId, bgImage);
    notifyListeners();
  }
}
