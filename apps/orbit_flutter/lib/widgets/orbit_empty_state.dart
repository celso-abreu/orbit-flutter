import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Estado vazio com ícone, título e descrição opcional.
class OrbitEmptyState extends StatelessWidget {
  const OrbitEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.titleStyle = OrbitAppleTokens.title3,
  });

  final IconData icon;
  final String title;
  final String? message;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Column(
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: 36,
            color: OrbitAppleTokens.secondaryLabel,
          ),
        ),
        const SizedBox(height: 12),
        Text(title, style: titleStyle),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(
            message,
            style: OrbitAppleTokens.subhead,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
