import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Gives widgets access to the Midnight Ledger colours: `context.lv.brandBrass`.
@immutable
class LvTheme extends ThemeExtension<LvTheme> {
  const LvTheme(this.colors);

  final LvColors colors;

  @override
  LvTheme copyWith({LvColors? colors}) => LvTheme(colors ?? this.colors);

  @override
  LvTheme lerp(LvTheme? other, double t) =>
      (other == null || t < 0.5) ? this : other;
}

extension LvContext on BuildContext {
  LvColors get lv => Theme.of(this).extension<LvTheme>()!.colors;
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

/// Material theme built only from generated tokens (spec §19, CLAUDE.md §5).
ThemeData buildLvTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? LvColors.dark : LvColors.light;
  final clear = c.bgBase.withValues(alpha: 0);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brandBrass,
    onPrimary: c.onBrass,
    secondary: c.truthSuggested,
    onSecondary: c.bgBase,
    error: c.stateMismatch,
    onError: c.bgBase,
    surface: c.bgRaised,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.bgSunken,
    surfaceContainerLow: c.bgBase,
    surfaceContainer: c.bgRaised,
    surfaceContainerHigh: c.bgOverlay,
    surfaceContainerHighest: c.bgOverlay,
    outline: c.lineStrong,
    outlineVariant: c.lineSubtle,
    shadow: c.elevationShadow,
    scrim: c.elevationShadow,
    surfaceTint: clear,
  );

  final text = const TextTheme(
    displayLarge: LvType.displayXl,
    displayMedium: LvType.displayL,
    headlineSmall: LvType.title,
    titleLarge: LvType.title,
    titleMedium: LvType.heading,
    titleSmall: LvType.body,
    bodyLarge: LvType.body,
    bodyMedium: LvType.body,
    bodySmall: LvType.bodyS,
    labelLarge: LvType.body,
    labelMedium: LvType.bodyS,
    labelSmall: LvType.caption,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(LvRadius.rInput),
    borderSide: BorderSide(color: c.lineStrong),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bgBase,
    canvasColor: c.bgBase,
    fontFamily: LvFonts.ui,
    fontFamilyFallback: LvFonts.scriptFallback,
    textTheme: text,
    dividerColor: c.lineSubtle,
    splashFactory: InkRipple.splashFactory,
    extensions: [LvTheme(c)],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bgBase,
      foregroundColor: c.textPrimary,
      surfaceTintColor: clear,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: LvType.heading.copyWith(color: c.textPrimary),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.bgOverlay,
        borderRadius: BorderRadius.circular(LvRadius.rInput),
        border: Border.all(color: c.lineSubtle),
      ),
      textStyle: LvType.bodyS.copyWith(color: c.textPrimary),
      padding: const EdgeInsets.symmetric(
        horizontal: LvSpace.s3,
        vertical: LvSpace.s2,
      ),
      waitDuration: LvMotion.emphasis,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.bgSunken,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: c.brandBrass, width: LvSize.focusWidth),
      ),
      hintStyle: LvType.body.copyWith(color: c.textSecondary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.brandBrass,
        foregroundColor: c.onBrass,
        minimumSize: const Size(LvSize.touchMin, LvSize.touchMin),
        textStyle: LvType.body.copyWith(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LvRadius.rInput),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.lineStrong),
        minimumSize: const Size(LvSize.touchMin, LvSize.touchMin),
        textStyle: LvType.body.copyWith(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LvRadius.rInput),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onBrass : c.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.brandBrass : c.bgSunken,
      ),
      trackOutlineColor: WidgetStatePropertyAll(c.lineStrong),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
