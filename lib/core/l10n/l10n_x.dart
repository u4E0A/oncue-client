import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

/// Concise BuildContext extension for localized UI copy and active [Locale].
extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  Locale get appLocale => Localizations.localeOf(this);
}
