import 'package:flutter/material.dart';

import 'screens/orbit_shell.dart';
import 'services/conversation_store.dart';
import 'services/model_settings_store.dart';
import 'services/orbit_auth_service.dart';
import 'theme/orbit_theme.dart';

/// Raiz do Orbit: tema, título e workspace.
///
/// O login foi removido por decisão de produto: o app abre direto no
/// workspace. `authService` (quando disponível) serve apenas aos conectores
/// Google; as conversas ficam neste aparelho.
class OrbitApp extends StatelessWidget {
  const OrbitApp({
    super.key,
    required this.store,
    this.authService,
    this.modelStore,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final ModelSettingsStore? modelStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orbit',
      debugShowCheckedModeBanner: false,
      theme: buildOrbitTheme(),
      home: OrbitShell(
        store: store,
        authService: authService,
        modelStore: modelStore,
      ),
    );
  }
}
