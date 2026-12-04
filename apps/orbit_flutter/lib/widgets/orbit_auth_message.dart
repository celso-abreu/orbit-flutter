import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

class OrbitAuthMessage extends StatelessWidget {
  const OrbitAuthMessage(this.message, {super.key, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: OrbitAppleTokens.groupedSurface,
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: OrbitAppleTokens.subhead.copyWith(
              color: isError
                  ? OrbitAppleTokens.destructive
                  : OrbitAppleTokens.secondaryLabel,
            ),
          ),
        ),
      );
}
