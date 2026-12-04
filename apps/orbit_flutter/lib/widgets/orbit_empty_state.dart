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
    this.messageStyle = OrbitAppleTokens.subhead,
    this.iconSize = 36,
    this.messageSpacing = 6,
  });

  final IconData icon;
  final String title;
  final String? message;
  final TextStyle titleStyle;
  final TextStyle messageStyle;
  final double iconSize;
  final double messageSpacing;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Column(
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: iconSize,
            color: OrbitAppleTokens.secondaryLabel,
          ),
        ),
        const SizedBox(height: 12),
        Text(title, style: titleStyle),
        if (message != null) ...[
          SizedBox(height: messageSpacing),
          Text(
            message,
            style: messageStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
