import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageManager {
  static late final SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  static String? getItem(String key) => prefs.getString(key);

  static Future<bool> setItem(String key, String value) =>
      prefs.setString(key, value);

  static Future<bool> deleteItem(String key) => prefs.remove(key);
}
