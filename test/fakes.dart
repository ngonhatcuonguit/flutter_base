import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';

class MemorySettings implements SettingsRepository {
  AppSettings value = defaultSettings;
  bool fail = false;

  @override
  Future<AppSettings> load() async {
    if (fail) throw Exception('disk unavailable');
    return value;
  }

  @override
  Future<void> save(AppSettings settings) async {
    if (fail) throw Exception('disk unavailable');
    value = settings;
  }
}
