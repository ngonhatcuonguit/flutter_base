import 'package:flutter_base/base/error_reporter.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';

/// A slow or unavailable preferences store must not block the first screen.
class LoadSettings {
  const LoadSettings(this._repository, this._report);

  final SettingsRepository _repository;
  final ErrorReporter _report;

  Future<AppSettings> call() async {
    try {
      return await _repository.load().timeout(const Duration(seconds: 3));
    } catch (error, stack) {
      _report(error, stack);
      return defaultSettings;
    }
  }
}
