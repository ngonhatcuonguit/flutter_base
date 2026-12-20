import 'package:flutter/widgets.dart';
import 'package:flutter_base/l10n/generated/app_localizations.dart';

export 'package:flutter_base/l10n/generated/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
