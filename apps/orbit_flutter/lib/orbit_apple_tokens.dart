import 'package:flutter/material.dart';

/// **Legado.** Ponte temporária para as telas que ainda não migraram para
/// `lib/ui/` (barra lateral, conectores, arquivadas, login).
///
/// Os valores agora apontam para a paleta "Órbita Privada" (`OrbitColors.dark`)
/// para que essas telas não destoem do Início/Conversa enquanto são
/// redesenhadas uma a uma. Código novo deve usar `OrbitColors`, `OrbitType`
/// e `OrbitSpace`; esta classe será removida ao fim da migração.
abstract final class OrbitAppleTokens {
  // Ênfase neutra (não âmbar): o âmbar só entra nas telas já revisadas.
  static const accent = Color(0xFFF2F0ED);
  static const accentPressed = Color(0xFFBAB7B3);
  static const destructive = Color(0xFFF47B74);
  static const success = Color(0xFFBAB7B3);

  static const pageBackground = Color(0xFF100E0C);
  static const sidebarBackground = Color(0xFF191714);
  static const groupedSurface = Color(0xFF191714);
  static const elevatedSurface = Color(0xFF22201D);
  static const controlSurface = Color(0xFF2C2A27);
  static const homeSurface = groupedSurface;
  static const homeSurfacePressed = Color(0xFF2C2A27);
  static const homeOutline = Color(0xFF716E6B);
  static const sidebarSurface = Color(0xFF191714);
  static const sidebarSurfacePressed = Color(0xFF2C2A27);
  static const sidebarSelected = Color(0xFF100E0C);
  static const sidebarSelectedBorder = Color(0xFF716E6B);
  // Linha decorativa: separação por tom, não por borda forte.
  static const separator = Color(0xFF32302D);

  static const primaryLabel = Color(0xFFF2F0ED);
  static const secondaryLabel = Color(0xFFBAB7B3);
  static const tertiaryLabel = Color(0xFF95928E);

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
  static const sidebarRow = TextStyle(
    fontSize: 17,
    height: 22 / 17,
  );
  static const sidebarConversation = TextStyle(
    fontSize: 15,
    height: 20 / 15,
  );
  static const sectionHeader = TextStyle(
    color: secondaryLabel,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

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
