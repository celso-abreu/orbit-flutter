import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/conversation_store.dart';
import '../services/orbit_auth_service.dart';
import '../widgets/orbit_loading_indicator.dart';
import 'google_sign_in_screen.dart';
import 'orbit_shell.dart';

/// Decide entre a tela de login e o workspace conforme o estado do Firebase.
///
/// Em release a sessão é obrigatória; em debug/profile é oferecido o acesso
/// de convidado, que mantém o histórico local separado por UID.
class OrbitAuthGate extends StatefulWidget {
  const OrbitAuthGate({
    super.key,
    required this.store,
    required this.authService,
    this.storeForUser,
  });

  final ConversationStore store;
  final OrbitAuthService authService;
  final ConversationStore Function(OrbitAuthUser? user)? storeForUser;

  @override
  State<OrbitAuthGate> createState() => _OrbitAuthGateState();
}

class _OrbitAuthGateState extends State<OrbitAuthGate> {
  late final Stream<OrbitAuthUser?> _authStateChanges;
  bool _guestMode = false;

  @override
  void initState() {
    super.initState();
    _authStateChanges = widget.authService.authStateChanges;
  }

  ConversationStore _storeForUser(OrbitAuthUser? user) {
    return widget.storeForUser?.call(user) ?? widget.store;
  }

  Widget _workspace(OrbitAuthUser? user) => OrbitShell(
        key: ValueKey<String>(user?.uid ?? 'guest'),
        store: _storeForUser(user),
        authService: widget.authService,
        authUser: user,
        isGuest: user == null,
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<OrbitAuthUser?>(
        stream: _authStateChanges,
        builder: (context, snapshot) {
          if (!_guestMode &&
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasError) {
            return const OrbitAuthLoadingScreen();
          }
          final user = snapshot.hasError ? null : snapshot.data;
          if (user != null) return _workspace(user);
          if (_guestMode) return _workspace(null);
          return GoogleSignInScreen(
            authService: widget.authService,
            sessionError: snapshot.hasError
                ? 'Não foi possível verificar a sessão. Tente entrar novamente.'
                : null,
            onContinueAsGuest:
                !kReleaseMode ? () => setState(() => _guestMode = true) : null,
          );
        },
      );
}

/// Tela exibida enquanto o Firebase resolve a sessão inicial.
class OrbitAuthLoadingScreen extends StatelessWidget {
  const OrbitAuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: OrbitLoadingIndicator(label: 'Verificando sessão'),
        ),
      );
}
