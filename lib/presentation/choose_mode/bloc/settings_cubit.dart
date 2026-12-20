import 'package:flutter_base/base/error_reporter.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef SettingsState = ({AppSettings settings, bool saveFailed});

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository, this._report, AppSettings initial)
    : super((settings: initial, saveFailed: false));

  final SettingsRepository _repository;
  final ErrorReporter _report;
  Future<void> _pending = Future.value();
  int _revision = 0;

  Future<void> updateTheme(AppThemeMode theme) =>
      _update((theme: theme, language: state.settings.language));

  Future<void> changeLocale(AppLanguage language) =>
      _update((theme: state.settings.theme, language: language));

  Future<void> reset() => _update(defaultSettings);

  Future<void> retry() => _update(state.settings);

  // Update the UI immediately, but serialize disk writes in user input order.
  Future<void> _update(AppSettings settings) {
    final revision = ++_revision;
    emit((settings: settings, saveFailed: false));
    return _pending = _pending.then((_) async {
      try {
        await _repository.save(settings);
      } catch (error, stack) {
        _report(error, stack);
        if (!isClosed && revision == _revision) {
          emit((settings: settings, saveFailed: true));
        }
      }
    });
  }
}
