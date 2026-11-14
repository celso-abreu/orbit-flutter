import 'package:flutter/widgets.dart';

/// Escala de espaçamento (grade de 4 dp). Substitui os valores soltos.
abstract final class OrbitSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
}

/// Raios de canto. Poucos valores, cada um com uso definido.
abstract final class OrbitRadius {
  /// Itens de menu, etiquetas, canto "cauda" do balão.
  static const double sm = 8;

  /// Campos, menus, diálogos pequenos.
  static const double md = 14;

  /// Balões de mensagem, drawer.
  static const double lg = 20;

  /// Composer.
  static const double xl = 26;

  static const double pill = 999;
}

/// Dimensões de componentes.
abstract final class OrbitSize {
  /// Alvo de toque mínimo (Material 3: 48 × 48 dp).
  static const double touch = 48;

  /// Diâmetro visual de botões circulares (o alvo continua 48).
  static const double control = 40;

  static const double icon = 24;
  static const double iconSm = 20;
  static const double iconXs = 16;

  static const double sidebarWidth = 304;

  /// Largura máxima da coluna de conversa/boas-vindas.
  static const double contentMax = 720;

  /// Medida máxima de leitura das respostas (~70 caracteres).
  static const double readingMeasure = 640;

  static const double composerMax = 760;
}

/// Window size classes do Material 3.
enum OrbitWindowClass { compact, medium, expanded }

abstract final class OrbitBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  static OrbitWindowClass classify(double width) {
    if (width >= expanded) return OrbitWindowClass.expanded;
    if (width >= medium) return OrbitWindowClass.medium;
    return OrbitWindowClass.compact;
  }

  static OrbitWindowClass of(BuildContext context) =>
      classify(MediaQuery.sizeOf(context).width);
}

/// Movimento: durações e curvas. Nenhuma curva com overshoot (Movimento 4;
/// cor e opacidade nunca "quicam").
abstract final class OrbitMotion {
  /// Pressionar (escala do botão).
  static const press = Duration(milliseconds: 100);

  /// Mudanças de cor/estado: foco, habilitar enviar.
  static const fast = Duration(milliseconds: 150);

  /// Trocas de conteúdo e de modo.
  static const base = Duration(milliseconds: 200);

  /// Entrada de mensagem.
  static const enter = Duration(milliseconds: 220);

  /// Entrada de mensagem quando "reduzir movimento" está ativo (só fade).
  static const enterReduced = Duration(milliseconds: 120);

  /// Uma volta do satélite no indicador de atividade.
  static const orbitPeriod = Duration(milliseconds: 1200);

  static const Curve standard = Curves.easeOut;
  static const Curve emphasized = Curves.easeOutCubic;

  /// `true` quando o sistema pede para reduzir movimento.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Duração que respeita "reduzir movimento" (zera transições decorativas).
  static Duration of(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}
