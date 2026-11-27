import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_session.dart';

/// Penyimpanan sesi lokal. Abstraksi ini memudahkan pengujian tanpa plugin.
abstract class SessionStorage {
  Future<AppSession?> read();

  Future<void> write(AppSession session);

  Future<void> clear();
}

/// Sesi disimpan sebagai satu string JSON di `SharedPreferences`.
///
/// Hanya data profil yang disimpan. Password tidak pernah disimpan.
class SharedPreferencesSessionStorage implements SessionStorage {
  SharedPreferencesSessionStorage({this.key = 'bas.session.v1'});

  /// Kunci tunggal yang dipakai untuk string JSON sesi.
  final String key;

  @override
  Future<AppSession?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clear();
        return null;
      }
      final session = AppSession.fromJson(decoded);
      if (session == null) {
        await clear();
        return null;
      }
      return session;
    } catch (error) {
      debugPrint('[Sesi] Data sesi rusak, dihapus: $error');
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(AppSession session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, jsonEncode(session.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(key);
  }
}
