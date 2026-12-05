import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../orbit_apple_tokens.dart';

/// Ícone circular usado nas listas de conectores e conversas.
///
/// Carrega o asset local quando existir (SVG ou PNG) e cai para o ícone
/// vetorial de `OrbitIcons` quando o serviço não tem marca própria.
class OrbitServiceIcon extends StatelessWidget {
  const OrbitServiceIcon({super.key, required this.icon, this.asset});

  final IconData icon;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    final asset = this.asset;
    final Widget iconContent;
    if (asset == null) {
      iconContent = Icon(icon, size: 22, color: OrbitAppleTokens.primaryLabel);
    } else {
      iconContent = SizedBox(
        width: 24,
        height: 24,
        child: asset.endsWith('.svg')
            ? SvgPicture.asset(asset, fit: BoxFit.contain)
            : Image.asset(
                asset,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
      );
    }

    return Container(
      width: OrbitAppleTokens.controlMinSize,
      height: OrbitAppleTokens.controlMinSize,
      decoration: const BoxDecoration(
        color: OrbitAppleTokens.controlSurface,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(child: iconContent),
    );
  }
}
