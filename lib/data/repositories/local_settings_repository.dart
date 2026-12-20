import 'dart:convert';

import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Store one snapshot, so resetting never clears unrelated keys.
final class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'settings.v1';

  @override
  Future<AppSettings> load() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return defaultSettings;
    return parse(raw);
  }

  static AppSettings parse(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return defaultSettings;
    }
    if (json is! Map<String, dynamic>) return defaultSettings;
    final theme = json['theme'];
    final languageCode = json['language'];
    return (
      theme: AppThemeMode.values.firstWhere(
        (mode) => mode.name == theme,
        orElse: () => defaultSettings.theme,
      ),
      language: AppLanguage.values.firstWhere(
        (language) => language.name == languageCode,
        orElse: () => defaultSettings.language,
      ),
    );
  }

  @override
  Future<void> save(AppSettings settings) => _preferences.setString(
    _key,
    jsonEncode({
      'theme': settings.theme.name,
      'language': settings.language.name,
    }),
  );
}
