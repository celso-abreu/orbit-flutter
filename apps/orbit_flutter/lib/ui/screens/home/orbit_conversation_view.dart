import 'package:flutter/material.dart';

import '../../../models/conversation.dart';
import '../../components/orbit_messages.dart';
import '../../theme/orbit_theme.dart';

/// Leitura da conversa.
///
/// - **Rolagem automática:** acompanha o fim enquanto a resposta chega, desde
///   que a pessoa esteja perto do fim. Se ela rolar para cima para reler,
///   nada se mexe e aparece "Novas mensagens".
/// - Ao abrir uma conversa, começa pelo fim.
/// - A mensagem nova entra com fade + 8 dp de subida (só fade com "reduzir
///   movimento").
class OrbitConversationView extends StatefulWidget {
  const OrbitConversationView({
    super.key,
    required this.conversation,
    required this.generatingTurnId,
  });

  final Conversation conversation;
  final String? generatingTurnId;

  @override
  State<OrbitConversationView> createState() => _OrbitConversationViewState();
}

class _OrbitConversationViewState extends State<OrbitConversationView> {
  /// Distância do fim (dp) em que ainda consideramos "acompanhando".
  static const _stickThreshold = 64.0;

  final _controller = ScrollController();
  bool _following = true;
  bool _hasUnseen = false;
  late final Set<String> _initialTurnIds = {
    for (final turn in widget.conversation.turns) turn.id,
  };
  final Set<String> _enteredTurnIds = {};

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToEnd());
  }

  @override
  void didUpdateWidget(OrbitConversationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.conversation.turns;
    final after = widget.conversation.turns;
    final newTurn = after.length > before.length;
    final grew = newTurn ||
        (after.isNotEmpty &&
            before.isNotEmpty &&
            after.last.response.length != before.last.response.length);
    if (newTurn) {
      // Quem acabou de enviar quer ver a própria mensagem e a resposta.
      _following = true;
      _hasUnseen = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
    } else if (grew) {
      if (_following) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToEnd());
      } else {
        // `build` roda logo após `didUpdateWidget`; não precisa de setState.
        _hasUnseen = true;
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final following =
        position.maxScrollExtent - position.pixels <= _stickThreshold;
    if (following != _following || (following && _hasUnseen)) {
      setState(() {
        _following = following;
        if (following) _hasUnseen = false;
      });
    }
  }

  void _jumpToEnd() {
    if (!mounted || !_controller.hasClients) return;
    _controller.jumpTo(_controller.position.maxScrollExtent);
  }

  void _scrollToEnd() {
    if (!mounted || !_controller.hasClients) return;
    final duration = OrbitMotion.of(context, OrbitMotion.enter);
    if (duration == Duration.zero) {
      _jumpToEnd();
      return;
    }
    _controller.animateTo(
      _controller.position.maxScrollExtent,
      duration: duration,
      curve: OrbitMotion.emphasized,
    );
  }

  Widget _buildTurn(BuildContext context, int index) {
    final turn = widget.conversation.turns[index];
    final generating = turn.id == widget.generatingTurnId;
    final content = Padding(
      padding: const EdgeInsets.only(bottom: OrbitSpace.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrbitUserMessage(
            text: turn.prompt.isEmpty
                ? 'Analise os arquivos anexados.'
                : turn.prompt,
            attachments: turn.attachments,
          ),
          const SizedBox(height: OrbitSpace.xl),
          OrbitAssistantMessage(
            text: turn.response,
            time: turn.createdAt,
            isGenerating: generating,
          ),
        ],
      ),
    );

    // Anima só a primeira montagem de um turno novo. A estrutura não muda
    // depois, para não recriar o texto a cada palavra recebida.
    final firstBuild = _enteredTurnIds.add(turn.id);
    final animate = firstBuild && !_initialTurnIds.contains(turn.id);
    return _EnterTransition(animate: animate, child: content);
  }

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final turns = widget.conversation.turns;
    return Stack(
      children: [
        Positioned.fill(
          child: SelectionArea(
            child: ListView.builder(
              controller: _controller,
              padding: const EdgeInsets.fromLTRB(
                OrbitSpace.xl,
                OrbitSpace.lg,
                OrbitSpace.xl,
                OrbitSpace.sm,
              ),
              itemCount: turns.length,
              itemBuilder: (context, index) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: OrbitSize.contentMax,
                  ),
                  child: _buildTurn(context, index),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: OrbitSpace.md,
          child: Center(
            child: _JumpToEndButton(
              visible: !_following,
              hasUnseen: _hasUnseen,
              colors: colors,
              onPressed: () {
                setState(() {
                  _following = true;
                  _hasUnseen = false;
                });
                _scrollToEnd();
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EnterTransition extends StatelessWidget {
  const _EnterTransition({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = OrbitMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0.0 : 1.0, end: 1),
      duration: reduced ? OrbitMotion.enterReduced : OrbitMotion.enter,
      curve: OrbitMotion.emphasized,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: reduced
            ? child
            : Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
    );
  }
}

/// "↓ Novas mensagens": aparece só quando a pessoa saiu do fim.
class _JumpToEndButton extends StatelessWidget {
  const _JumpToEndButton({
    required this.visible,
    required this.hasUnseen,
    required this.colors,
    required this.onPressed,
  });

  final bool visible;
  final bool hasUnseen;
  final OrbitColors colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final reduced = OrbitMotion.reduced(context);
    const duration = OrbitMotion.fast;
    final shape = BorderRadius.circular(OrbitRadius.pill);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: duration,
        curve: OrbitMotion.standard,
        child: AnimatedScale(
          scale: visible || reduced ? 1 : 0.9,
          duration: duration,
          curve: OrbitMotion.standard,
          child: ExcludeSemantics(
            excluding: !visible,
            child: Tooltip(
              message: 'Ir para o fim da conversa',
              child: Material(
                color: colors.surfacePressed,
                borderRadius: shape,
                child: InkWell(
                  borderRadius: shape,
                  onTap: onPressed,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: OrbitSize.touch - OrbitSpace.sm,
                      minWidth: OrbitSize.touch,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrbitSpace.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_downward_rounded,
                            size: OrbitSize.iconSm,
                            color: colors.contentPrimary,
                          ),
                          if (hasUnseen) ...[
                            const SizedBox(width: OrbitSpace.sm),
                            Text(
                              'Novas mensagens',
                              style: OrbitType.label.copyWith(
                                color: colors.contentPrimary,
                              ),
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
        ),
      ),
    );
  }
}
