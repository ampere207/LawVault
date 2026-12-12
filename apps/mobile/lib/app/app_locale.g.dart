// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_locale.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
/// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
/// The choice is remembered across restarts.

@ProviderFor(AppLocale)
final appLocaleProvider = AppLocaleProvider._();

/// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
/// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
/// The choice is remembered across restarts.
final class AppLocaleProvider extends $NotifierProvider<AppLocale, Locale> {
  /// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
  /// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
  /// The choice is remembered across restarts.
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  AppLocale create() => AppLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$appLocaleHash() => r'0e06b70508d1ece83d6496f54ed58db21cdc50a0';

/// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
/// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
/// The choice is remembered across restarts.

abstract class _$AppLocale extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
