import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import 'orbit_loading_indicator.dart';
class ConnectorActionButton extends StatelessWidget {
  const ConnectorActionButton({super.key,
    required this.connectorName,
    required this.connected,
    required this.connecting,
    required this.enabled,
    required this.onConnect,
  });

  final String connectorName;
  final bool connected;
  final bool connecting;
  final bool enabled;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    if (connecting) {
      return Semantics(
        liveRegion: true,
        label: 'Conectando serviço',
        child: SizedBox(
          width: OrbitAppleTokens.controlMinSize,
          height: OrbitAppleTokens.controlMinSize,
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: OrbitAppleTokens.accent,
              ),
            ),
          ),
        ),
      );
    }
    if (connected) {
      return Semantics(
        label: 'Conectado',
        child: SizedBox(
          height: OrbitAppleTokens.controlMinSize,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                OrbitIcons.checkCircle,
                color: OrbitAppleTokens.success,
                size: 20,
              ),
              const SizedBox(width: 6),
              const Text('Conectado', style: OrbitAppleTokens.footnote),
            ],
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Conectar $connectorName',
      child: TextButton(
        onPressed: enabled ? onConnect : null,
        child: const Text('Conectar'),
      ),
    );
  }
}
