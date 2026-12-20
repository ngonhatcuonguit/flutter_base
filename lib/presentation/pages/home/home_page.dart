import 'package:flutter/material.dart';
import 'package:flutter_base/common/widgets/button/basic_app_button.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/l10n/l10n.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/presentation/pages/home/theme_picker.dart';
import 'package:flutter_base/presentation/pages/language/language_page.dart';
import 'package:flutter_base/presentation/widgets/dialogs/base_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.environment});

  final Environment environment;

  Future<void> _reset(BuildContext context) async {
    final text = context.l10n;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: text.resetTitle,
      message: text.resetMessage,
      confirmLabel: text.confirm,
    );
    if (context.mounted && confirmed) {
      await context.read<SettingsCubit>().reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettingsCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      child: const Icon(Icons.layers_rounded, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        AppConfig.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (environment == Environment.dev) ...[
                      const SizedBox(width: 10),
                      Text(
                        'DEV',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 36),
                Text(
                  text.settings,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 28),
                Text(text.appearance, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                ThemePicker(
                  value: state.settings.theme,
                  onChanged: cubit.updateTheme,
                ),
                const SizedBox(height: 28),
                Material(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.translate_rounded),
                        title: Text(text.language),
                        subtitle: Text(state.settings.language.label(text)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            Navigator.pushNamed(context, LanguagePage.route),
                      ),
                      const Divider(indent: 56, endIndent: 16, height: 1),
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(text.licenses),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: AppConfig.title,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (state.saveFailed) ...[
                  Text(text.saveFailed, style: TextStyle(color: colors.error)),
                  const SizedBox(height: 8),
                  BasicAppButton(onPressed: cubit.retry, title: text.retry),
                ],
                TextButton.icon(
                  onPressed: state.settings == defaultSettings
                      ? null
                      : () => _reset(context),
                  icon: const Icon(Icons.restore_rounded),
                  label: Text(text.reset),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
