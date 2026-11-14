import 'package:flutter/material.dart';

/// Papéis de cor da identidade "Órbita Privada".
///
/// Nomes descrevem **função**, nunca o lugar onde a cor aparece. Widgets leem
/// estes valores com [OrbitColors.of]; nenhum widget deve declarar hex.
///
/// Só existe a instância [dark] por enquanto. Um tema claro futuro é outra
/// instância desta mesma classe, sem mudar os widgets.
///
/// Contrastes (WCAG 2.x, calculados) estão em `docs/design/02-pesquisa-e-direcao.md`.
@immutable
class OrbitColors extends ThemeExtension<OrbitColors> {
  const OrbitColors({
    required this.brightness,
    required this.surfaceBase,
    required this.surfaceRaised,
    required this.surfaceOverlay,
    required this.surfacePressed,
    required this.lineHairline,
    required this.lineStrong,
    required this.contentPrimary,
    required this.contentSecondary,
    required this.contentTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.eclipse,
    required this.eclipseContainer,
    required this.danger,
    required this.success,
  });

  final Brightness brightness;

  /// Fundo da página.
  final Color surfaceBase;

  /// Camada acima da base: composer, sidebar.
  final Color surfaceRaised;

  /// Camada flutuante: menus, balão do usuário, diálogos.
  final Color surfaceOverlay;

  /// Estado pressionado e superfícies de controle tonais.
  final Color surfacePressed;

  /// Linha decorativa, apenas para separar itens de lista.
  final Color lineHairline;

  /// Borda que delimita controles (≥ 3:1 sobre todas as superfícies).
  final Color lineStrong;

  final Color contentPrimary;
  final Color contentSecondary;
  final Color contentTertiary;

  /// Âmbar de sinal: ação, foco e atividade. Nunca decorativo, nunca erro.
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;

  /// "Eclipse": modo anônimo.
  final Color eclipse;
  final Color eclipseContainer;

  final Color danger;
  final Color success;

  /// Anel de foco. É o mesmo âmbar das ações, por definição.
  Color get focusRing => accent;

  static const dark = OrbitColors(
    brightness: Brightness.dark,
    surfaceBase: Color(0xFF100E0C),
    surfaceRaised: Color(0xFF191714),
    surfaceOverlay: Color(0xFF22201D),
    surfacePressed: Color(0xFF2C2A27),
    lineHairline: Color(0xFF32302D),
    lineStrong: Color(0xFF716E6B),
    contentPrimary: Color(0xFFF2F0ED),
    contentSecondary: Color(0xFFBAB7B3),
    contentTertiary: Color(0xFF95928E),
    accent: Color(0xFFF3AE51),
    onAccent: Color(0xFF100E0C),
    accentContainer: Color(0xFF3C2A13),
    onAccentContainer: Color(0xFFF7D19C),
    eclipse: Color(0xFF9CC4DD),
    eclipseContainer: Color(0xFF172933),
    danger: Color(0xFFF47B74),
    success: Color(0xFF85CF95),
  );

  static OrbitColors of(BuildContext context) =>
      Theme.of(context).extension<OrbitColors>() ?? dark;

  @override
  OrbitColors copyWith({
    Brightness? brightness,
    Color? surfaceBase,
    Color? surfaceRaised,
    Color? surfaceOverlay,
    Color? surfacePressed,
    Color? lineHairline,
    Color? lineStrong,
    Color? contentPrimary,
    Color? contentSecondary,
    Color? contentTertiary,
    Color? accent,
    Color? onAccent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? eclipse,
    Color? eclipseContainer,
    Color? danger,
    Color? success,
  }) {
    return OrbitColors(
      brightness: brightness ?? this.brightness,
      surfaceBase: surfaceBase ?? this.surfaceBase,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceOverlay: surfaceOverlay ?? this.surfaceOverlay,
      surfacePressed: surfacePressed ?? this.surfacePressed,
      lineHairline: lineHairline ?? this.lineHairline,
      lineStrong: lineStrong ?? this.lineStrong,
      contentPrimary: contentPrimary ?? this.contentPrimary,
      contentSecondary: contentSecondary ?? this.contentSecondary,
      contentTertiary: contentTertiary ?? this.contentTertiary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      eclipse: eclipse ?? this.eclipse,
      eclipseContainer: eclipseContainer ?? this.eclipseContainer,
      danger: danger ?? this.danger,
      success: success ?? this.success,
    );
  }

  @override
  OrbitColors lerp(covariant ThemeExtension<OrbitColors>? other, double t) {
    if (other is! OrbitColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return OrbitColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      surfaceBase: mix(surfaceBase, other.surfaceBase),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      surfaceOverlay: mix(surfaceOverlay, other.surfaceOverlay),
      surfacePressed: mix(surfacePressed, other.surfacePressed),
      lineHairline: mix(lineHairline, other.lineHairline),
      lineStrong: mix(lineStrong, other.lineStrong),
      contentPrimary: mix(contentPrimary, other.contentPrimary),
      contentSecondary: mix(contentSecondary, other.contentSecondary),
      contentTertiary: mix(contentTertiary, other.contentTertiary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentContainer: mix(accentContainer, other.accentContainer),
      onAccentContainer: mix(onAccentContainer, other.onAccentContainer),
      eclipse: mix(eclipse, other.eclipse),
      eclipseContainer: mix(eclipseContainer, other.eclipseContainer),
      danger: mix(danger, other.danger),
      success: mix(success, other.success),
    );
  }
}
