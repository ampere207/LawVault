import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_locale.g.dart';

/// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
/// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
@riverpod
class AppLocale extends _$AppLocale {
  @override
  Locale build() => const Locale('en');

  Locale get locale => state;
  set locale(Locale value) => state = value;
}

/// Languages offered on the Me screen, each named in its own script.
const appLanguages = <({Locale locale, String name, bool draft})>[
  (locale: Locale('en'), name: 'English', draft: false),
  (locale: Locale('hi'), name: 'हिन्दी', draft: true),
  (locale: Locale('kn'), name: 'ಕನ್ನಡ', draft: true),
];
