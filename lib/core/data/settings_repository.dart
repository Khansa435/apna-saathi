import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over shared_preferences (Technical Brief §13).
/// All on-device, no cloud. Holds language, user name, weather override
/// city, and the caregiver-onboarded flag.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kLanguageCode = 'language_code'; // 'en' | 'ur'
  static const _kUserName = 'user_name';
  static const _kOverrideCity = 'weather_override_city';
  static const _kCaregiverOnboarded = 'caregiver_onboarded';

  static Future<SettingsRepository> create() async {
    return SettingsRepository(await SharedPreferences.getInstance());
  }

  String? get languageCode => _prefs.getString(_kLanguageCode);
  Future<void> setLanguageCode(String code) =>
      _prefs.setString(_kLanguageCode, code);

  String? get userName => _prefs.getString(_kUserName);
  Future<void> setUserName(String name) =>
      _prefs.setString(_kUserName, name.trim());

  String? get overrideCity => _prefs.getString(_kOverrideCity);
  Future<void> setOverrideCity(String city) =>
      _prefs.setString(_kOverrideCity, city);

  bool get caregiverOnboarded =>
      _prefs.getBool(_kCaregiverOnboarded) ?? false;
  Future<void> setCaregiverOnboarded(bool value) =>
      _prefs.setBool(_kCaregiverOnboarded, value);

  /// True once a language has been chosen at least once (first-launch gate).
  bool get hasCompletedFirstLaunch =>
      languageCode != null && (userName?.isNotEmpty ?? false);
}
