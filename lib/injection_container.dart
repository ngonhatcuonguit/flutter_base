import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_base/base/error_reporter.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/data/repositories/local_settings_repository.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/domain/repository/settings_repository.dart';
import 'package:flutter_base/domain/usecases/load_settings.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/services/api_client.dart';
import 'package:flutter_base/services/network_service.dart';
import 'package:flutter_base/services/token_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Each bootstrap owns its registrations. Call reset() when the container ends.
GetIt initializeDependencies(AppConfig config, ErrorReporter report) {
  final sl = GetIt.asNewInstance();
  sl.registerSingleton<AppConfig>(config);
  sl.registerLazySingleton<TokenStore>(
    () => SecureTokenStore(const FlutterSecureStorage()),
  );
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(config, sl()),
    dispose: (client) => client.close(),
  );
  sl.registerLazySingleton<NetworkService>(
    () => NetworkService(Connectivity(), report),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => LocalSettingsRepository(SharedPreferencesAsync()),
  );
  sl.registerFactory(() => LoadSettings(sl(), report));
  sl.registerFactoryParam<SettingsCubit, AppSettings, void>(
    (initial, _) => SettingsCubit(sl(), report, initial),
  );
  return sl;
}
