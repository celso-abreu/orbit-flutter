import 'package:flutter/material.dart';

import 'screens/orbit_auth_gate.dart';
import 'screens/orbit_shell.dart';
import 'services/conversation_store.dart';
import 'services/orbit_auth_service.dart';
import 'theme/orbit_theme.dart';

/// Raiz do Orbit: tema, título e escolha entre login e workspace.
class OrbitApp extends StatelessWidget {
  const OrbitApp({
    super.key,
    required this.store,
    this.authService,
    this.storeForUser,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final ConversationStore Function(OrbitAuthUser? user)? storeForUser;

  @override
  Widget build(BuildContext context) {
    final authService = this.authService;
    return MaterialApp(
      title: 'Orbit',
      debugShowCheckedModeBanner: false,
      theme: buildOrbitTheme(),
      home: authService == null
          ? OrbitShell(store: store)
          : OrbitAuthGate(
              store: store,
              authService: authService,
              storeForUser: storeForUser,
            ),
    );
  }
}
