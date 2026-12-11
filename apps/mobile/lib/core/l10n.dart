import 'package:flutter/widgets.dart';
import 'package:lawvault_mobile/l10n/gen/app_localizations.dart';

export 'package:lawvault_mobile/l10n/gen/app_localizations.dart'
    show AppLocalizations;

extension L10nX on BuildContext {
  /// Strings for the current locale; English when no localizations are installed (bare widget tests).
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
