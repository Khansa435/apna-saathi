import 'package:flutter/material.dart';

import '../data/settings_repository.dart';

/// Owns the user's name and the caregiver-onboarded flag. Persisted
/// on-device only (brief §13). No accounts, no cloud.
class UserProvider extends ChangeNotifier {
  UserProvider(this._settings)
      : _name = _settings.userName ?? '',
        _caregiverOnboarded = _settings.caregiverOnboarded;

  final SettingsRepository _settings;

  String _name;
  bool _caregiverOnboarded;

  String get name => _name;
  bool get hasName => _name.trim().isNotEmpty;
  bool get caregiverOnboarded => _caregiverOnboarded;

  Future<void> setName(String name) async {
    _name = name.trim();
    await _settings.setUserName(_name);
    notifyListeners();
  }

  Future<void> setCaregiverOnboarded(bool value) async {
    _caregiverOnboarded = value;
    await _settings.setCaregiverOnboarded(value);
    notifyListeners();
  }
}
