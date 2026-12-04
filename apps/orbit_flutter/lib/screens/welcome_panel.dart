import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

class WelcomePanel extends StatelessWidget {
  const WelcomePanel({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 720;
          final contentWidth = isCompact ? constraints.maxWidth : 720.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              OrbitAppleTokens.screenMargin,
              40,
              OrbitAppleTokens.screenMargin,
              28,
            ),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: constraints.maxHeight - 68),
              child: Center(
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.blur_circular,
                          size: 56,
                          color: OrbitAppleTokens.secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: const Text(
                          'O que devemos criar?',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.largeTitle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Escreva sua mensagem abaixo para começar.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.secondaryBody,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
}
