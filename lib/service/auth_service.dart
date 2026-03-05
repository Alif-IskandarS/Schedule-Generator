import 'dart:convert';

import 'local_storage.dart';

class AuthService {
  static const _userKey = 'current_user';

  static Map<String, dynamic>? getCurrentUser() {
    final raw = LocalStorageManager.getItem(_userKey);
    if (raw == null) return null;
    return Map<String, dynamic>.from(json.decode(raw));
  }

  static Future<void> login(String email, String password) async {
    final user = {'email': email};
    await LocalStorageManager.setItem(_userKey, json.encode(user));
  }

  static Future<void> logout() async {
    await LocalStorageManager.deleteItem(_userKey);
  }
}
