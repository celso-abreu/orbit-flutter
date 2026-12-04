import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Título e descrição que abrem as páginas secundárias.
class OrbitPageIntro extends StatelessWidget {
  const OrbitPageIntro({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: OrbitAppleTokens.largeTitle),
            ),
            const SizedBox(height: 8),
            Text(description, style: OrbitAppleTokens.secondaryBody),
          ],
        ),
      );
}
