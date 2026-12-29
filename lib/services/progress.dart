import 'package:shared_preferences/shared_preferences.dart';

class Progress {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int stars(int level) => _prefs.getInt('stars_$level') ?? 0;

  static bool unlocked(int level) => level == 0 || stars(level - 1) > 0;

  static Future<void> save(int level, int value) async {
    if (value > stars(level)) await _prefs.setInt('stars_$level', value);
  }

  static bool get soundOn => _prefs.getBool('sound') ?? true;
  static bool get musicOn => _prefs.getBool('music') ?? true;
  static Future<void> setSound(bool v) => _prefs.setBool('sound', v);
  static Future<void> setMusic(bool v) => _prefs.setBool('music', v);

  static int get totalStars {
    var total = 0;
    for (var i = 0; i < 100; i++) {
      total += stars(i);
    }
    return total;
  }

  static String get accessory => _prefs.getString('accessory') ?? 'none';
  static Future<void> setAccessory(String id) =>
      _prefs.setString('accessory', id);

  static Future<void> clear() async {
    await _prefs.remove('accessory');
    for (var i = 0; i < 100; i++) {
      await _prefs.remove('stars_$i');
    }
  }
}
