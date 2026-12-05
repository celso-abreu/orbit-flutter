import 'package:flutter/material.dart';

/// Semantic visual tokens for Orbit's Apple-inspired dark appearance.
///
/// The neutral palette comes from the supplied reference: near-black #0B0B0B,
/// layered charcoal surfaces, #D9D9D9 labels and white emphasis. Destructive
/// red is the intentional semantic exception required for destructive actions.
abstract final class OrbitAppleTokens {
  static const accent = Color(0xFFFFFFFF);
  static const accentPressed = Color(0xFFD9D9D9);
  static const destructive = Color(0xFFFF6B6B);
  static const success = Color(0xFFD9D9D9);

  static const pageBackground = Color(0xFF0B0B0B);
  static const sidebarBackground = Color(0xFF1A1A1A);
  static const groupedSurface = Color(0xFF1A1A1A);
  static const elevatedSurface = Color(0xFF333333);
  static const controlSurface = Color(0xFF333333);
  static const homeSurface = groupedSurface;
  static const homeSurfacePressed = Color(0xFF333333);
  static const homeOutline = Color(0xFF6B6B6B);
  static const sidebarSurface = Color(0xFF1A1A1A);
  static const sidebarSurfacePressed = Color(0xFF333333);
  static const sidebarSelected = Color(0xFF0B0B0B);
  static const sidebarSelectedBorder = Color(0xFF6B6B6B);
  static const separator = Color(0xFF6B6B6B);

  /// Realce âmbar usado pelo modo de chat anônimo (único matiz quente do app).
  static const privacyHighlight = Color(0xFFFF9F0A);

  static const primaryLabel = Color(0xFFFFFFFF);
  static const secondaryLabel = Color(0xFFD9D9D9);
  static const tertiaryLabel = Color(0xFFD9D9D9);

  // Superfícies e textos do composer e da busca de conectores.
  //
  // São mais claros que [groupedSurface]/[elevatedSurface] de propósito: o
  // composer vive sobre o fundo da página e precisa de contraste próprio.
  static const composerSurface = Color(0xFF1C1C1E);
  static const composerOutline = Color(0xFF2C2C2E);
  static const composerInput = Color(0xFFF2F2F7);
  static const composerHint = Color(0xFF8E8E93);
  static const composerButtonSurface = Color(0xFF2C2C2E);
  static const composerButtonLabel = Color(0xFFE5E5E7);
  static const composerButtonDisabledSurface = Color(0xFF242426);
  static const composerButtonDisabledLabel = Color(0xFF636366);
  static const composerMenuSurface = Color(0xFF252528);
  static const composerMenuOutline = Color(0xFF38383A);

  static const screenMargin = 20.0;
  static const compactScreenMargin = 16.0;
  static const controlMinSize = 44.0;
  static const sidebarRowMinHeight = 52.0;
  static const listRowMinHeight = 60.0;
  static const controlRadius = 12.0;
  static const cardRadius = 18.0;
  static const sheetRadius = 24.0;

  static const largeTitle = TextStyle(
    color: primaryLabel,
    fontSize: 34,
    height: 41 / 34,
    fontWeight: FontWeight.w600,
  );
  static const title1 = TextStyle(
    color: primaryLabel,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w600,
  );
  static const title2 = TextStyle(
    color: primaryLabel,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );
  static const title3 = TextStyle(
    color: primaryLabel,
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    color: primaryLabel,
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w600,
  );
  static const headline = TextStyle(
    color: primaryLabel,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    color: primaryLabel,
    fontSize: 17,
    height: 22 / 17,
  );
  static const callout = TextStyle(
    color: primaryLabel,
    fontSize: 16,
    height: 21 / 16,
  );
  static const secondaryBody = TextStyle(
    color: secondaryLabel,
    fontSize: 16,
    height: 21 / 16,
  );
  static const subhead = TextStyle(
    color: secondaryLabel,
    fontSize: 15,
    height: 20 / 15,
  );
  static const footnote = TextStyle(
    color: secondaryLabel,
    fontSize: 13,
    height: 18 / 13,
  );
  static const caption = TextStyle(
    color: tertiaryLabel,
    fontSize: 12,
    height: 16 / 12,
  );
  static const sidebarRow = TextStyle(fontSize: 17, height: 22 / 17);
  static const sidebarConversation = TextStyle(fontSize: 15, height: 20 / 15);
  static const sectionHeader = TextStyle(
    color: secondaryLabel,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  // Superfícies de controle do composer e da barra superior (um degrau acima
  // do fundo da página), para que a hierarquia de profundidade venha de
  // tons e nunca de sombras.
  static const composerSurface = Color(0xFF1C1C1E);
  static const composerControl = Color(0xFF2C2C2E);
  static const composerControlBorder = Color(0xFF38383A);
  static const composerControlForeground = Color(0xFFE5E5E7);
  static const controlDisabled = Color(0xFF242426);
  static const controlDisabledForeground = Color(0xFF636366);
  static const menuSurface = Color(0xFF252528);
  static const inputText = Color(0xFFF2F2F7);
  static const inputHint = Color(0xFF8E8E93);

  /// Âmbar semântico: modo anônimo e estados que pedem atenção.
  static const warning = Color(0xFFFF9F0A);

  static Color separatorFor(BuildContext context) {
    return MediaQuery.highContrastOf(context) ? primaryLabel : separator;
  }

  static bool usesLargeText(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(17) > 24;
  }

  static Duration motionDuration(BuildContext context, Duration base) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
  }
}
