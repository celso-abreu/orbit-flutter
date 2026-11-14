import 'package:flutter/material.dart';

import 'orbit_colors.dart';
import 'orbit_tokens.dart';
import 'orbit_typography.dart';

export 'orbit_colors.dart';
export 'orbit_tokens.dart';
export 'orbit_typography.dart';

/// Constrói o [ThemeData] completo a partir dos papéis de cor.
///
/// Todo componente Material (botões, menus, campos, diálogos, chips, snackbar)
/// passa a falar a mesma linguagem visual sem estilos locais. Para um tema
/// claro futuro, basta passar outra instância de [OrbitColors].
ThemeData buildOrbitTheme([OrbitColors c = OrbitColors.dark]) {
  final scheme = ColorScheme(
    brightness: c.brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentContainer,
    onPrimaryContainer: c.onAccentContainer,
    secondary: c.contentSecondary,
    onSecondary: c.surfaceBase,
    secondaryContainer: c.surfacePressed,
    onSecondaryContainer: c.contentPrimary,
    tertiary: c.eclipse,
    onTertiary: c.surfaceBase,
    tertiaryContainer: c.eclipseContainer,
    onTertiaryContainer: c.contentPrimary,
    error: c.danger,
    onError: c.surfaceBase,
    surface: c.surfaceBase,
    onSurface: c.contentPrimary,
    onSurfaceVariant: c.contentSecondary,
    surfaceDim: c.surfaceBase,
    surfaceBright: c.surfacePressed,
    surfaceContainerLowest: c.surfaceBase,
    surfaceContainerLow: c.surfaceRaised,
    surfaceContainer: c.surfaceOverlay,
    surfaceContainerHigh: c.surfacePressed,
    surfaceContainerHighest: c.surfacePressed,
    outline: c.lineStrong,
    outlineVariant: c.lineHairline,
    inverseSurface: c.contentPrimary,
    onInverseSurface: c.surfaceBase,
    inversePrimary: c.accentContainer,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );
  final text = OrbitType.textTheme(c);
  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(OrbitRadius.md),
  );
  OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(OrbitRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: c.brightness,
    colorScheme: scheme,
    fontFamily: OrbitType.sansFamily,
    textTheme: text,
    extensions: <ThemeExtension<dynamic>>[c],
    scaffoldBackgroundColor: c.surfaceBase,
    canvasColor: c.surfaceBase,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    focusColor: c.accent.withValues(alpha: 0.16),
    hoverColor: c.contentPrimary.withValues(alpha: 0.04),
    highlightColor: c.contentPrimary.withValues(alpha: 0.06),
    splashColor: c.contentPrimary.withValues(alpha: 0.08),
    iconTheme: IconThemeData(color: c.contentSecondary, size: OrbitSize.icon),
    dividerTheme: DividerThemeData(
      color: c.lineHairline,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.surfaceBase,
      foregroundColor: c.contentPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleMedium,
      iconTheme: IconThemeData(color: c.contentSecondary, size: OrbitSize.icon),
      actionsIconTheme:
          IconThemeData(color: c.contentSecondary, size: OrbitSize.icon),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.contentSecondary,
        minimumSize: const Size.square(OrbitSize.touch),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.surfacePressed,
        disabledForegroundColor: c.contentTertiary,
        minimumSize: const Size(64, OrbitSize.touch),
        textStyle: OrbitType.label.copyWith(fontWeight: FontWeight.w600),
        shape: controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.contentPrimary,
        disabledForegroundColor: c.contentTertiary,
        minimumSize: const Size(OrbitSize.touch, OrbitSize.touch),
        textStyle: OrbitType.label.copyWith(fontWeight: FontWeight.w600),
        shape: controlShape,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surfaceRaised,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OrbitSpace.lg,
        vertical: OrbitSpace.md,
      ),
      hintStyle: OrbitType.body.copyWith(color: c.contentTertiary),
      labelStyle: OrbitType.body.copyWith(color: c.contentSecondary),
      floatingLabelStyle: OrbitType.label.copyWith(color: c.accent),
      border: fieldBorder(c.lineStrong),
      enabledBorder: fieldBorder(c.lineStrong),
      focusedBorder: fieldBorder(c.focusRing, 2),
      errorBorder: fieldBorder(c.danger),
      focusedErrorBorder: fieldBorder(c.danger, 2),
      disabledBorder: fieldBorder(c.lineHairline),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.32),
      selectionHandleColor: c.accent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceOverlay,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      textStyle: OrbitType.body.copyWith(color: c.contentPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OrbitRadius.md),
        side: BorderSide(color: c.lineHairline),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceOverlay,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      contentTextStyle: OrbitType.body.copyWith(color: c.contentSecondary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OrbitRadius.xl),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceOverlay,
      modalBackgroundColor: c.surfaceOverlay,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: c.lineStrong,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OrbitRadius.xl),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.surfacePressed,
      contentTextStyle: OrbitType.body.copyWith(color: c.contentPrimary),
      actionTextColor: c.accent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OrbitRadius.md),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surfacePressed,
        borderRadius: BorderRadius.circular(OrbitRadius.sm),
      ),
      textStyle: OrbitType.caption.copyWith(color: c.contentPrimary),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surfaceOverlay,
      selectedColor: c.contentPrimary,
      deleteIconColor: c.contentSecondary,
      side: BorderSide(color: c.lineHairline),
      labelStyle: OrbitType.label.copyWith(color: c.contentPrimary),
      secondaryLabelStyle: OrbitType.label.copyWith(color: c.surfaceBase),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OrbitRadius.sm),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      scrimColor: Colors.black.withValues(alpha: 0.56),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(OrbitRadius.lg),
        ),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.lineHairline,
      circularTrackColor: Colors.transparent,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.lineStrong.withValues(alpha: 0.6)),
      thickness: const WidgetStatePropertyAll(4.0),
      radius: const Radius.circular(OrbitRadius.sm),
    ),
  );
}
