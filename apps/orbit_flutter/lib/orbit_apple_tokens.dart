import 'package:flutter/material.dart';

/// Visual tokens used only by the Apple-inspired home and navigation surfaces.
///
/// The app retains its Orbit blue accent while using semantic, high-contrast
/// dark colors suited to the existing dark application theme.
abstract final class OrbitAppleTokens {
  static const accent = Color(0xFF6BA9FF);
  static const primaryLabel = Color(0xFFF5F5F7);
  static const secondaryLabel = Color(0xFFB8BAC0);

  static const homeSurface = Color(0xFF222225);
  static const homeSurfacePressed = Color(0xFF2B3C50);
  static const homeOutline = Color(0xFF3C3C40);

  static const sidebarBackground = Color(0xFF1C1C1E);
  static const sidebarSurface = Color(0xFF27272A);
  static const sidebarSurfacePressed = Color(0xFF323238);
  static const sidebarSelected = Color(0xFF29496E);
  static const sidebarSelectedBorder = Color(0xFF7CADFF);
  static const separator = Color(0xFF3A3A3C);

  static const screenMargin = 20.0;
  static const controlMinSize = 44.0;
  static const sidebarRowMinHeight = 52.0;
  static const controlRadius = 12.0;
  static const cardRadius = 18.0;

  static const largeTitle = TextStyle(
    color: primaryLabel,
    fontSize: 34,
    height: 1.2,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    color: primaryLabel,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    color: primaryLabel,
    fontSize: 17,
    height: 1.35,
  );
  static const secondaryBody = TextStyle(
    color: secondaryLabel,
    fontSize: 16,
    height: 1.35,
  );
  static const sidebarRow = TextStyle(
    fontSize: 17,
    height: 1.25,
  );
  static const sidebarConversation = TextStyle(
    fontSize: 15,
    height: 1.25,
  );
  static const sectionHeader = TextStyle(
    color: secondaryLabel,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

}
