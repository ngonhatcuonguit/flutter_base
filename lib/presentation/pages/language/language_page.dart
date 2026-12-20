import 'package:flutter/material.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/l10n/l10n.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

extension LanguageLabel on AppLanguage {
  String label(AppLocalizations l10n) => switch (this) {
    AppLanguage.system => l10n.deviceLanguage,
    AppLanguage.vi => 'Tiếng Việt',
    AppLanguage.en => 'English',
  };
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  static const route = '/language';

  @override
  Widget build(BuildContext context) {
    final selected = context.select(
      (SettingsCubit cubit) => cubit.state.settings.language,
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.language)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: RadioGroup<AppLanguage>(
              groupValue: selected,
              onChanged: (value) {
                if (value == null) return;
                context.read<SettingsCubit>().changeLocale(value);
                Navigator.pop(context);
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final language in AppLanguage.values)
                    RadioListTile<AppLanguage>(
                      title: Text(language.label(context.l10n)),
                      value: language,
                      selected: selected == language,
                      controlAffinity: ListTileControlAffinity.trailing,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
