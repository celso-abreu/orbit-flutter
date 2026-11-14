import 'package:flutter/material.dart';

import 'orbit_colors.dart';

/// Escala tipográfica da identidade "Órbita Privada".
///
/// Instrument Sans para interface e leitura; uma instância mais estreita
/// (largura 92) para o display; JetBrains Mono **apenas** em leituras de estado
/// (no máximo uma por tela). Os estilos aqui não têm cor: a cor vem do papel
/// em [OrbitType.textTheme] ou de [OrbitColors] no widget.
abstract final class OrbitType {
  /// `true` quando a escala de fonte do sistema pede layouts empilhados
  /// (mesma regra de `OrbitAppleTokens.usesLargeText`: 17pt > 24pt, ~1,41×).
  static bool usesLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(17) > 24;

  static const sansFamily = 'InstrumentSans';
  static const displayFamily = 'InstrumentSansDisplay';
  static const monoFamily = 'JetBrainsMono';

  /// Título do início. 30/36, semibold, largura 92.
  static const display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
  );

  /// Títulos de página. 20/26.
  static const title = TextStyle(
    fontFamily: sansFamily,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  /// Barra superior e títulos de seção. 17/24.
  static const headline = TextStyle(
    fontFamily: sansFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
  );

  /// Texto de interface e mensagens do usuário. 16/24 (16 evita zoom em campos).
  static const body = TextStyle(
    fontFamily: sansFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  /// Respostas do Orbit: entrelinha maior para leitura longa. 16/25.
  static const reading = TextStyle(
    fontFamily: sansFamily,
    fontSize: 16,
    height: 25 / 16,
    fontWeight: FontWeight.w400,
  );

  /// Botões e itens de menu. 14/20.
  static const label = TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );

  /// Metadados. 12/16.
  static const caption = TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Leitura de estado (CAIXA ALTA aplicada no widget). 11/14, mono.
  static const readout = TextStyle(
    fontFamily: monoFamily,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.8,
  );

  /// Mapeia a escala para os papéis do Material, para que menus, chips,
  /// diálogos e campos herdem a mesma tipografia.
  static TextTheme textTheme(OrbitColors c) {
    final primary = c.contentPrimary;
    final secondary = c.contentSecondary;
    return TextTheme(
      displayLarge: display.copyWith(color: primary),
      displayMedium: display.copyWith(color: primary),
      displaySmall: display.copyWith(color: primary),
      headlineLarge: display.copyWith(color: primary),
      headlineMedium: title.copyWith(color: primary),
      headlineSmall: title.copyWith(color: primary),
      titleLarge: title.copyWith(color: primary),
      titleMedium: headline.copyWith(color: primary),
      titleSmall: label.copyWith(color: primary, fontWeight: FontWeight.w600),
      bodyLarge: body.copyWith(color: primary),
      bodyMedium: body.copyWith(
        color: primary,
        fontSize: 14,
        height: 20 / 14,
      ),
      bodySmall: caption.copyWith(color: secondary),
      labelLarge: label.copyWith(color: primary),
      labelMedium: caption.copyWith(color: secondary),
      labelSmall: caption.copyWith(color: secondary, fontSize: 11),
    );
  }
}
