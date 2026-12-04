import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Tema escuro do Orbit, compartilhado entre o app e os testes.
///
/// Os valores vêm de `OrbitAppleTokens`; qualquer ajuste visual global deve
/// ser feito aqui para manter a interface consistente.
ThemeData buildOrbitTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: OrbitAppleTokens.pageBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: OrbitAppleTokens.accent,
        brightness: Brightness.dark,
        surface: OrbitAppleTokens.groupedSurface,
        error: OrbitAppleTokens.destructive,
      ).copyWith(
        primary: OrbitAppleTokens.accent,
        onPrimary: OrbitAppleTokens.pageBackground,
        secondary: OrbitAppleTokens.secondaryLabel,
        onSecondary: OrbitAppleTokens.pageBackground,
        onSurface: OrbitAppleTokens.primaryLabel,
      ),
      splashFactory: NoSplash.splashFactory,
      dividerColor: OrbitAppleTokens.separator,
      appBarTheme: const AppBarTheme(
        backgroundColor: OrbitAppleTokens.pageBackground,
        foregroundColor: OrbitAppleTokens.primaryLabel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: OrbitAppleTokens.title3,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OrbitAppleTokens.groupedSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: OrbitAppleTokens.callout.copyWith(
          color: OrbitAppleTokens.secondaryLabel,
        ),
        hintStyle: OrbitAppleTokens.callout.copyWith(
          color: OrbitAppleTokens.tertiaryLabel,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          borderSide: const BorderSide(color: OrbitAppleTokens.separator),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          borderSide: const BorderSide(color: Color(0xFF38383A)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            OrbitAppleTokens.controlMinSize,
            OrbitAppleTokens.controlMinSize,
          ),
          backgroundColor: OrbitAppleTokens.primaryLabel,
          foregroundColor: OrbitAppleTokens.pageBackground,
          textStyle: OrbitAppleTokens.headline,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(OrbitAppleTokens.controlRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            OrbitAppleTokens.controlMinSize,
            OrbitAppleTokens.controlMinSize,
          ),
          foregroundColor: OrbitAppleTokens.primaryLabel,
          textStyle: OrbitAppleTokens.headline,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: OrbitAppleTokens.secondaryLabel,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: OrbitAppleTokens.elevatedSurface,
        textStyle: OrbitAppleTokens.callout,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          side: const BorderSide(color: OrbitAppleTokens.separator),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: OrbitAppleTokens.elevatedSurface,
        contentTextStyle: OrbitAppleTokens.callout,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
        ),
      ),
    );
