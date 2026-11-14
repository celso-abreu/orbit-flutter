import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../services/orbit_auth_service.dart';
import '../../components/orbit_mark.dart';
import '../../components/orbit_status.dart';
import '../../theme/orbit_theme.dart';

/// Mensagem de login para a pessoa. `null` quando ela cancelou (não é erro).
///
/// Nunca devolve `toString()`, código de plataforma ou nome de exceção: o
/// detalhe técnico vai para o log em [OrbitSignInScreen].
String? orbitSignInErrorMessage(Object error) {
  if (error is GoogleSignInException) return googleSignInErrorMessage(error);
  if (error is OrbitAuthException) return error.message;
  return 'Não foi possível entrar com Google. Verifique sua conexão e tente '
      'novamente.';
}

/// Frase mostrada quando o login não pode ser usado neste build/aparelho.
const orbitSignInUnavailableMessage =
    'O login com Google ainda não está disponível nesta versão do app.';

/// Login (Etapa 6c).
///
/// Mesma composição do Início: marca orbital, título em display com segunda
/// linha terciária e uma leitura de estado. Ancorado embaixo no celular,
/// centrado a partir de 600 dp. O botão do Google segue a variante clara das
/// diretrizes de marca (fundo claro, "G" colorido, texto escuro) e não gasta o
/// âmbar, que fica para foco e atividade.
class OrbitSignInScreen extends StatefulWidget {
  const OrbitSignInScreen({
    super.key,
    required this.authService,
    required this.onContinueAsGuest,
    this.sessionError,
  });

  final OrbitAuthService authService;

  /// Só existe fora do modo release.
  final VoidCallback? onContinueAsGuest;
  final String? sessionError;

  @override
  State<OrbitSignInScreen> createState() => _OrbitSignInScreenState();
}

class _OrbitSignInScreenState extends State<OrbitSignInScreen> {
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
      debugPrint('Falha no login: $error');
      if (!mounted) return;
      setState(() => _errorMessage = orbitSignInErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final unavailableReason = widget.authService.signInUnavailableReason;
    final error = _errorMessage ?? widget.sessionError;
    final centered = OrbitBreakpoints.of(context) != OrbitWindowClass.compact;

    Widget display(Widget child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: OrbitMark()),
        const SizedBox(height: OrbitSpace.xl),
        display(
          Semantics(
            header: true,
            child: Text(
              'Entrar no Orbit',
              style: OrbitType.display.copyWith(color: colors.contentPrimary),
            ),
          ),
        ),
        display(
          Text(
            'Sua conta é criada automaticamente no primeiro acesso.',
            style: OrbitType.display.copyWith(color: colors.contentTertiary),
          ),
        ),
        const SizedBox(height: OrbitSpace.lg),
        const OrbitReadout(
          items: [
            OrbitReadoutItem('Conta Google'),
            OrbitReadoutItem('Histórico local'),
          ],
          semanticsLabel: 'Entrada com a conta Google. O histórico fica salvo '
              'neste aparelho.',
        ),
        const SizedBox(height: OrbitSpace.xxxl),
        _GoogleButton(
          signingIn: _isSigningIn,
          onPressed:
              _isSigningIn || unavailableReason != null ? null : _signIn,
        ),
        if (unavailableReason != null)
          _Notice(
            message: orbitSignInUnavailableMessage,
            color: colors.contentSecondary,
            // O motivo é técnico (OAuth, Firebase): útil para quem desenvolve,
            // nunca para quem usa o app.
            developerDetail: kReleaseMode ? null : unavailableReason,
          )
        else if (error != null)
          _Notice(message: error, color: colors.danger),
        const SizedBox(height: OrbitSpace.lg),
        Text(
          'Drive, Gmail e outros serviços são pedidos depois, um de cada vez, '
          'e sempre só para leitura.',
          style: OrbitType.caption.copyWith(color: colors.contentTertiary),
        ),
        if (widget.onContinueAsGuest != null) ...[
          const SizedBox(height: OrbitSpace.xl),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('continue-as-guest-button'),
              onPressed: widget.onContinueAsGuest,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrbitSpace.md,
                ),
              ),
              child: const Text('Continuar como convidado'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: OrbitSpace.md),
            child: Text(
              'Disponível só durante o desenvolvimento.',
              style: OrbitType.caption.copyWith(color: colors.contentTertiary),
            ),
          ),
        ],
      ],
    );

    const padding = EdgeInsets.fromLTRB(
      OrbitSpace.xl,
      OrbitSpace.xxl,
      OrbitSpace.xl,
      OrbitSpace.xl,
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight > padding.vertical
                    ? constraints.maxHeight - padding.vertical
                    : 0,
              ),
              child: Align(
                alignment:
                    centered ? Alignment.center : Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cores da variante "neutra" do botão nas diretrizes de marca do Google
/// Sign-In (fundo #F2F2F2, texto #1F1F1F, sem contorno). São de outra marca e
/// independem do tema, por isso ficam aqui e não em [OrbitColors].
/// Contraste do texto: 14,72:1; do botão sobre surfaceBase: 17,21:1.
abstract final class _GoogleBrand {
  static const fill = Color(0xFFF2F2F2);
  static const label = Color(0xFF1F1F1F);
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.signingIn, required this.onPressed});

  final bool signingIn;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return FilledButton(
      key: const Key('google-sign-in-button'),
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _GoogleBrand.fill,
        foregroundColor: _GoogleBrand.label,
        // Desabilitado/conectando: contentSecondary sobre surfacePressed.
        disabledBackgroundColor: colors.surfacePressed,
        disabledForegroundColor: colors.contentSecondary,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: OrbitType.body.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (signingIn)
            const OrbitActivity(size: 18)
          else
            ExcludeSemantics(
              child: SvgPicture.asset(
                'assets/google_2026/google_g.svg',
                width: 18,
                height: 18,
              ),
            ),
          const SizedBox(width: OrbitSpace.md),
          Flexible(
            child: Text(
              signingIn ? 'Conectando…' : 'Continuar com o Google',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Aviso abaixo do botão: texto simples, sem caixa (separação por tom/cor).
class _Notice extends StatelessWidget {
  const _Notice({
    required this.message,
    required this.color,
    this.developerDetail,
  });

  final String message;
  final Color color;
  final String? developerDetail;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: OrbitSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: OrbitType.label.copyWith(color: color),
            ),
          ),
          if (developerDetail != null) ...[
            const SizedBox(height: OrbitSpace.sm),
            Text(
              'Para desenvolvimento',
              style: OrbitType.caption.copyWith(
                color: colors.contentTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              developerDetail!,
              style: OrbitType.caption.copyWith(color: colors.contentTertiary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Verificando a sessão: o mesmo indicador único de atividade do app.
class OrbitAuthLoadingScreen extends StatelessWidget {
  const OrbitAuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Semantics(
            liveRegion: true,
            label: 'Verificando sessão',
            child: const OrbitActivity(size: 28),
          ),
        ),
      );
}
