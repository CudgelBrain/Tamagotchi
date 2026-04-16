import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  final bool useLcdFilter;
  final String language; // 'en' or 'jp'
  final bool soundEnabled;
  final double volume;
  final String preferredCharacterType; // 'random', 'kid', 'rabbit', 'gecko', 'sloth'

  Settings({
    required this.useLcdFilter,
    required this.language,
    required this.soundEnabled,
    required this.volume,
    required this.preferredCharacterType,
  });

  Settings copyWith({
    bool? useLcdFilter,
    String? language,
    bool? soundEnabled,
    double? volume,
    String? preferredCharacterType,
  }) {
    return Settings(
      useLcdFilter: useLcdFilter ?? this.useLcdFilter,
      language: language ?? this.language,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      volume: volume ?? this.volume,
      preferredCharacterType:
          preferredCharacterType ?? this.preferredCharacterType,
    );
  }
}

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier()
    : super(
        Settings(
          useLcdFilter: false,
          language: 'jp',
          soundEnabled: true,
          volume: 0.5,
          preferredCharacterType: 'random',
        ),
      ) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = Settings(
      useLcdFilter: prefs.getBool('useLcdFilter') ?? false,
      language: prefs.getString('language') ?? 'jp',
      soundEnabled: prefs.getBool('soundEnabled') ?? true,
      volume: prefs.getDouble('volume') ?? 0.5,
      preferredCharacterType: prefs.getString('preferredCharacterType') ?? 'random',
    );
  }

  void setLcdFilter(bool value) async {
    state = state.copyWith(useLcdFilter: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useLcdFilter', value);
  }

  void setLanguage(String value) async {
    state = state.copyWith(language: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);
  }

  void setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', value);
  }

  void setVolume(double value) async {
    state = state.copyWith(volume: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume', value);
  }

  void setPreferredCharacterType(String value) async {
    state = state.copyWith(preferredCharacterType: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('preferredCharacterType', value);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>((
  ref,
) {
  return SettingsNotifier();
});
