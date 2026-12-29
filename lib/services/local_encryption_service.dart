import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-layer AES-256-GCM encryption for locally persisted health payloads.
/// Migrates legacy plaintext JSON transparently on read.
class LocalEncryptionService {
  static const String _prefix = 'enc:v1:';
  static const String _masterKeyPref = 'bloom_local_aes_key_v1';

  static Future<Uint8List> _getOrCreateMasterKey(
    SharedPreferences prefs,
  ) async {
    final existing = prefs.getString(_masterKeyPref);
    if (existing != null && existing.isNotEmpty) {
      try {
        final decoded = base64Decode(existing);
        if (decoded.length == 32) return Uint8List.fromList(decoded);
      } catch (_) {}
    }

    final rng = Random.secure();
    final key = Uint8List.fromList(
      List<int>.generate(32, (_) => rng.nextInt(256)),
    );
    await prefs.setString(_masterKeyPref, base64Encode(key));
    return key;
  }

  static Uint8List _deriveKey(Uint8List masterKey, String? scope) {
    final bytes = <int>[...masterKey, ...utf8.encode(scope ?? 'local')];
    return Uint8List.fromList(sha256.convert(bytes).bytes);
  }

  static Future<String> encrypt(
    String plaintext,
    SharedPreferences prefs, {
    String? userScope,
  }) async {
    final master = await _getOrCreateMasterKey(prefs);
    final key = _deriveKey(master, userScope);
    final rng = Random.secure();
    final nonce = Uint8List.fromList(
      List<int>.generate(12, (_) => rng.nextInt(256)),
    );

    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), 128, nonce, Uint8List(0)),
      );

    final input = Uint8List.fromList(utf8.encode(plaintext));
    final encrypted = cipher.process(input);
    final combined = Uint8List(nonce.length + encrypted.length)
      ..setAll(0, nonce)
      ..setAll(nonce.length, encrypted);

    return '$_prefix${base64Encode(combined)}';
  }

  static Future<String?> decrypt(
    String stored,
    SharedPreferences prefs, {
    String? userScope,
  }) async {
    if (!stored.startsWith(_prefix)) {
      // Legacy plaintext JSON; return as-is so caller can migrate on next save.
      return stored;
    }

    try {
      final raw = base64Decode(stored.substring(_prefix.length));
      if (raw.length <= 12) return null;
      final nonce = Uint8List.sublistView(raw, 0, 12);
      final ciphertext = Uint8List.sublistView(raw, 12);

      final master = await _getOrCreateMasterKey(prefs);
      final key = _deriveKey(master, userScope);

      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(KeyParameter(key), 128, nonce, Uint8List(0)),
        );

      final decrypted = cipher.process(ciphertext);
      return utf8.decode(decrypted);
    } catch (_) {
      return null;
    }
  }
}
