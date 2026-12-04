import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../services/orbit_auth_service.dart';
import '../widgets/orbit_auth_message.dart';
import '../widgets/orbit_loading_indicator.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({
    super.key,
    required this.authService,
    required this.onContinueAsGuest,
    this.sessionError,
  });

  final OrbitAuthService authService;
  final VoidCallback? onContinueAsGuest;
  final String? sessionError;

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  bool _isSigningIn = false;
  String? _errorMessage;

  Future<void> _signIn() async {
    if (_isSigningIn || widget.authService.signInUnavailableReason != null) {
      return;
    }
    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });
    try {
      await widget.authService.signInWithGoogle();
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _loginErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  String _loginErrorMessage(Object error) {
    if (error is OrbitAuthException) return error.message;
    if (error is GoogleSignInException) {
      return error.description ?? 'Erro na autenticação Google: ${error.code}';
    }
    if (error is PlatformException) {
      return error.message ?? 'Erro na autenticação Google: ${error.code}';
    }
    return 'Não foi possível entrar com Google. Tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    final unavailableReason = widget.authService.signInUnavailableReason;
    final message = _errorMessage ?? widget.sessionError;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(OrbitAppleTokens.screenMargin),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight > 40
                    ? constraints.maxHeight - 40
                    : 0.0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.blur_circular,
                          color: OrbitAppleTokens.primaryLabel,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Entrar no Orbit',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.largeTitle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Continue com sua conta Google. No primeiro acesso, '
                        'sua conta Orbit será criada automaticamente.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.secondaryBody,
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        key: const Key('google-sign-in-button'),
                        onPressed: _isSigningIn || unavailableReason != null
                            ? null
                            : _signIn,
                        icon: _isSigningIn
                            ? const OrbitLoadingIndicator(
                                size: 20,
                                color: OrbitAppleTokens.pageBackground,
                              )
                            : const Icon(OrbitIcons.accountCircle),
                        label: Text(
                          _isSigningIn ? 'Conectando…' : 'Continuar com Google',
                        ),
                      ),
                      if (unavailableReason != null) ...[
                        const SizedBox(height: 16),
                        OrbitAuthMessage(unavailableReason),
                      ],
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        OrbitAuthMessage(message, isError: true),
                      ],
                      const SizedBox(height: 16),
                      const Text(
                        'As permissões de Drive, Gmail e outros serviços são '
                        'solicitadas separadamente, somente quando você conectar cada serviço.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.footnote,
                      ),
                      if (widget.onContinueAsGuest != null) ...[
                        const SizedBox(height: 20),
                        TextButton(
                          key: const Key('continue-as-guest-button'),
                          onPressed: widget.onContinueAsGuest,
                          child: const Text('Continuar como convidado'),
                        ),
                        const Text(
                          'Acesso de convidado disponível durante o desenvolvimento.',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.caption,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
