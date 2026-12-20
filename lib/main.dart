import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_base/app.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/domain/usecases/load_settings.dart';
import 'package:flutter_base/injection_container.dart';
import 'package:flutter_base/l10n/l10n.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/services/error_reporter.dart';
import 'package:flutter_base/services/network_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers(reportError);
  try {
    final config = AppConfig(
      environment: Environment.values.byName(appFlavor ?? 'dev'),
    );
    final sl = initializeDependencies(config, reportError);
    final initial = await sl<LoadSettings>()();
    runApp(
      App(
        environment: config.environment,
        createSettings: () => sl<SettingsCubit>(param1: initial),
        network: sl<NetworkService>().watch(),
      ),
    );
  } catch (error, stack) {
    reportError(error, stack);
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(
                builder: (context) => Text(context.l10n.startupError),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
