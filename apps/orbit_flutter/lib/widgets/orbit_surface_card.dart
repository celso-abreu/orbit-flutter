import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Cartão padrão de agrupamento do Orbit.
///
/// Usa os tokens de superfície, raio e separador (incluindo alto contraste),
/// evitando repetir a mesma decoração em cada tela.
class OrbitSurfaceCard extends StatelessWidget {
  const OrbitSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.minHeight,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? minHeight;

  @override
  Widget build(BuildContext context) => Container(
        constraints: minHeight == null
            ? null
            : BoxConstraints(minHeight: minHeight!),
        padding: padding,
        decoration: BoxDecoration(
          color: OrbitAppleTokens.groupedSurface,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
        ),
        child: child,
      );
}
