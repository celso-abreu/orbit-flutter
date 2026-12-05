import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Indicador de progresso com rótulo para leitores de tela.
///
/// Substitui os `CircularProgressIndicator` repetidos com `Semantics`
/// espalhados pela interface e mantém o tamanho/peso consistentes.
class OrbitLoadingIndicator extends StatelessWidget {
  const OrbitLoadingIndicator({
    super.key,
    this.label,
    this.size = 28,
    this.strokeWidth = 2,
    this.color = OrbitAppleTokens.accent,
  });

  /// Rótulo anunciado quando a região deve ser lida em voz alta.
  final String? label;
  final double size;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
    );
    final label = this.label;
    if (label == null) return indicator;
    return Semantics(liveRegion: true, label: label, child: indicator);
  }
}
