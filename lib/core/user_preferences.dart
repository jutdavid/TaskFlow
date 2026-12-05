import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales no sensibles (no es una sesión autenticada).
class UserPreferences {
  UserPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _nameKey = 'user_name';
  static const defaultName = 'Estudiante';

  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? defaultName;

  Future<void> saveName(String name) async {
    await _preferences.setString(_nameKey, name.trim());
  }
}
