import 'package:flutter/material.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/core/configs/theme/app_theme.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/l10n/l10n.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/presentation/pages/home/home_page.dart';
import 'package:flutter_base/presentation/pages/language/language_page.dart';
import 'package:flutter_base/presentation/widgets/network/network_status_banner.dart';
import 'package:flutter_base/services/network_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.environment,
    required this.createSettings,
    required this.network,
  });

  final Environment environment;
  final SettingsCubit Function() createSettings;
  final Stream<NetworkStatus> network;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createSettings(),
    child: BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final settings = state.settings;
        return MaterialApp(
          title: AppConfig.title,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: switch (settings.theme) {
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
            AppThemeMode.system => ThemeMode.system,
          },
          locale: settings.language == AppLanguage.system
              ? null
              : Locale(settings.language.name),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: NetworkStatusBanner(status: network, child: child!),
          ),
          routes: {
            '/': (_) => HomePage(environment: environment),
            LanguagePage.route: (_) => const LanguagePage(),
          },
        );
      },
    ),
  );
}
