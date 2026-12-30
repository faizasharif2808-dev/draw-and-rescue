import 'package:shared_preferences/shared_preferences.dart';

class Progress {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int stars(int level) => _prefs.getInt('stars_$level') ?? 0;

  static bool unlocked(int level) => level == 0 ||
      stars(level - 1) > 0 ||
      (_prefs.getBool('skip_${level - 1}') ?? false);

  static Future<void> setSkipped(int level) =>
      _prefs.setBool('skip_$level', true);

  static bool get voiceOn => _prefs.getBool('voice') ?? true;
  static bool get vibrationOn => _prefs.getBool('vibration') ?? true;
  static bool get autoHint => _prefs.getBool('autoHint') ?? true;
  static double get volume => _prefs.getDouble('volume') ?? 0.3;
  static int get difficulty => _prefs.getInt('difficulty') ?? 1;
  static double get speed => _prefs.getDouble('speed') ?? 1.5;
  static int get lineColor => _prefs.getInt('lineColor') ?? 0xFF4E342E;
  static Future<void> set(String key, Object v) async {
    if (v is bool) await _prefs.setBool(key, v);
    if (v is int) await _prefs.setInt(key, v);
    if (v is double) await _prefs.setDouble(key, v);
  }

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

  static int get coins => _prefs.getInt('coins') ?? 0;
  static Future<void> addCoins(int n) => _prefs.setInt('coins', coins + n);

  static String get character => _prefs.getString('character') ?? 'chick';
  static Future<void> setCharacter(String id) =>
      _prefs.setString('character', id);

  static bool owns(String id) => _prefs.getBool('own_$id') ?? false;

  static Future<bool> buy(String id, int price) async {
    if (owns(id)) return true;
    if (coins < price) return false;
    await addCoins(-price);
    await _prefs.setBool('own_$id', true);
    return true;
  }

  static bool worldDone(int world) =>
      List.generate(10, (i) => stars(world * 10 + i)).every((s) => s > 0);

  static double get lineWidth => _prefs.getDouble('lineWidth') ?? 0.14;
  static bool get leftButtons => _prefs.getBool('leftButtons') ?? false;
  static bool get calm => _prefs.getBool('calm') ?? false;
  static int get breakMinutes => _prefs.getInt('break') ?? 0;

  static String get _today => DateTime.now().toString().substring(0, 10);
  static bool get dailyDone => _prefs.getString('daily') == _today;
  static Future<void> claimDaily() async {
    if (dailyDone) return;
    await _prefs.setString('daily', _today);
    await addCoins(30);
  }

  static Future<void> clear() async {
    await _prefs.remove('daily');
    for (final key in [
      'coins',
      'character',
      'own_duck',
      'own_bunny',
      'own_umbrella',
    ]) {
      await _prefs.remove(key);
    }
    await _prefs.remove('accessory');
    for (var i = 0; i < 100; i++) {
      await _prefs.remove('stars_$i');
      await _prefs.remove('skip_$i');
    }
  }
}
