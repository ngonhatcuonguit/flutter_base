import 'dart:async';

import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/data/repositories/local_settings_repository.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';
import 'package:flutter_base/domain/usecases/load_settings.dart';
import 'package:flutter_base/injection_container.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class _Preferences extends Fake implements SharedPreferencesAsync {
  final data = <String, String>{'anotherFeature': 'keep'};

  @override
  Future<String?> getString(String key) async => data[key];

  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }
}

class _SlowStore extends MemorySettings {
  final gate = Completer<void>();
  int writes = 0;

  @override
  Future<void> save(AppSettings settings) async {
    if (++writes == 1) await gate.future;
    await super.save(settings);
  }
}

void main() {
  test(
    'settings persist across instances without changing unrelated preferences',
    () async {
      final storage = _Preferences();
      const options = (theme: AppThemeMode.dark, language: AppLanguage.system);
      await LocalSettingsRepository(storage).save(options);
      expect(await LocalSettingsRepository(storage).load(), options);
      expect(storage.data['anotherFeature'], 'keep');
    },
  );

  test('corrupt and old values fall back independently', () {
    for (final raw in ['{', 'null', '[]', '{"language": 42}']) {
      expect(LocalSettingsRepository.parse(raw), defaultSettings);
    }
    expect(
      LocalSettingsRepository.parse('{"theme":"dark","language":"retired"}'),
      (theme: AppThemeMode.dark, language: AppLanguage.vi),
    );
  });

  test('bootstrap falls back to defaults when the store fails', () async {
    final errors = <Object>[];
    final load = LoadSettings(
      MemorySettings()..fail = true,
      (error, _) => errors.add(error),
    );
    expect(await load(), defaultSettings);
    expect(errors, hasLength(1));
  });

  test('rapid changes are applied immediately and written in order', () async {
    final repo = _SlowStore();
    final cubit = SettingsCubit(repo, (_, _) {}, defaultSettings);
    addTearDown(cubit.close);
    final first = cubit.updateTheme(AppThemeMode.dark);
    final second = cubit.changeLocale(AppLanguage.en);
    await Future<void>.delayed(Duration.zero);
    expect(repo.writes, 1);
    expect(cubit.state.settings.language, AppLanguage.en);
    repo.gate.complete();
    await Future.wait([first, second]);
    expect(repo.value, cubit.state.settings);
  });

  test('an older failure cannot override a newer identical choice', () async {
    final repo = _SlowStore();
    final cubit = SettingsCubit(repo, (_, _) {}, defaultSettings);
    addTearDown(cubit.close);
    final first = cubit.updateTheme(AppThemeMode.dark);
    final latest = cubit.updateTheme(AppThemeMode.dark);
    await Future<void>.delayed(Duration.zero);
    repo.gate.completeError(Exception('temporary error'));
    await Future.wait([first, latest]);
    expect(cubit.state.saveFailed, isFalse);
    expect(repo.value, cubit.state.settings);
  });

  test(
    'container resolves the production graph with a replaceable store',
    () async {
      final sl = initializeDependencies(
        AppConfig(environment: Environment.prod),
        (_, _) {},
      );
      addTearDown(sl.reset);
      await sl.unregister<SettingsRepository>();
      sl.registerSingleton<SettingsRepository>(MemorySettings());
      final initial = await sl<LoadSettings>()();
      final cubit = sl<SettingsCubit>(param1: initial);
      addTearDown(cubit.close);
      expect(cubit.state.settings, defaultSettings);
      expect(sl<ApiClient>(), same(sl<ApiClient>()));
    },
  );
}
