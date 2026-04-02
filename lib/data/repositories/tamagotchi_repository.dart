import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tamagotchi.dart';

class TamagotchiRepository {
  static const String _key = 'tamagotchi_data';

  Future<void> saveTamagotchi(Tamagotchi tamagotchi) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(tamagotchi.toJson());
    await prefs.setString(_key, jsonString);
  }

  Future<Tamagotchi?> loadTamagotchi() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return null;
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return Tamagotchi.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
