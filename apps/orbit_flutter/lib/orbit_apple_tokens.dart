import 'package:flutter/material.dart';

/// Semantic visual tokens for Orbit's Apple-inspired dark appearance.
///
/// Orbit currently ships with a deliberate dark theme. These values keep the
/// brand blue while providing the label, grouped-surface and control hierarchy
/// needed across mobile and desktop views.
abstract final class OrbitAppleTokens {
  static const accent = Color(0xFF6BA9FF);
  static const accentPressed = Color(0xFF3E77BE);
  static const destructive = Color(0xFFFF6B6B);
  static const success = Color(0xFF63D297);

  static const pageBackground = Color(0xFF111113);
  static const sidebarBackground = Color(0xFF1C1C1E);
  static const groupedSurface = Color(0xFF222225);
  static const elevatedSurface = Color(0xFF2A2A2E);
  static const controlSurface = Color(0xFF303036);
  static const homeSurface = groupedSurface;
  static const homeSurfacePressed = Color(0xFF2B3C50);
  static const homeOutline = Color(0xFF414147);
  static const sidebarSurface = Color(0xFF27272A);
  static const sidebarSurfacePressed = Color(0xFF35353B);
  static const sidebarSelected = Color(0xFF29496E);
  static const sidebarSelectedBorder = Color(0xFF7CADFF);
  static const separator = Color(0xFF44444A);

  static const primaryLabel = Color(0xFFF5F5F7);
  static const secondaryLabel = Color(0xFFB8BAC0);
  static const tertiaryLabel = Color(0xFF8E9098);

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
    return MediaQuery.highContrastOf(context)
        ? const Color(0xFF767680)
        : separator;
  }

  static bool usesLargeText(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(17) > 24;
  }

  static Duration motionDuration(BuildContext context, Duration base) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
  }
}
