import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';
import 'orbit_dashed.dart';
import 'orbit_animated_size.dart';

enum _AddAction { files, connectors }

/// Campo de mensagem do Orbit.
///
/// Estados: vazio · foco · com texto · com anexos · gerando · anônimo.
/// - Continua **editável** enquanto o Orbit responde; só o envio fica
///   bloqueado e o botão vira "Parar resposta".
/// - Vazio: uma linha `[+] campo [enviar]` (`composer-inline-actions`).
///   Com conteúdo: o campo cresce e as ações descem (`composer-bottom-actions`).
/// - Microfone, câmera e galeria ficam ocultos até existirem de verdade.
class OrbitComposer extends StatefulWidget {
  const OrbitComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.attachments,
    required this.isGenerating,
    required this.onAttach,
    required this.onOpenConnectors,
    required this.onRemoveAttachment,
    required this.onSend,
    required this.onStop,
    this.anonymous = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> attachments;
  final bool isGenerating;
  final bool anonymous;
  final VoidCallback onAttach;
  final VoidCallback onOpenConnectors;
  final ValueChanged<String> onRemoveAttachment;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  State<OrbitComposer> createState() => _OrbitComposerState();
}

class _OrbitComposerState extends State<OrbitComposer> {
  // Mantém o estado do campo (foco, seleção) quando o layout muda.
  final GlobalKey _fieldSubtreeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_handleFocus);
  }

  @override
  void didUpdateWidget(OrbitComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocus);
      widget.focusNode.addListener(_handleFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocus);
    super.dispose();
  }

  void _handleFocus() => setState(() {});

  void _handleAddAction(_AddAction action) {
    switch (action) {
      case _AddAction.files:
        widget.onAttach();
      case _AddAction.connectors:
        widget.onOpenConnectors();
    }
  }

  Widget _buildField({required bool compact}) {
    final colors = OrbitColors.of(context);
    return Semantics(
      textField: true,
      label: 'Mensagem para o Orbit',
      child: TextField(
        key: const Key('composer-input'),
        controller: widget.controller,
        focusNode: widget.focusNode,
        minLines: 1,
        maxLines: compact ? 1 : 6,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: OrbitType.body.copyWith(color: colors.contentPrimary),
        decoration: InputDecoration(
          hintText: widget.anonymous
              ? 'Pergunte sem deixar rastro'
              : 'Pergunte ao Orbit',
          hintStyle: OrbitType.body.copyWith(color: colors.contentTertiary),
          filled: false,
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: OrbitSpace.xs,
            vertical: compact ? OrbitSpace.md : OrbitSpace.sm,
          ),
        ),
      ),
    );
  }

  Widget _buildAddMenu() {
    final colors = OrbitColors.of(context);
    return PopupMenuButton<_AddAction>(
      key: const Key('composer-add-menu'),
      tooltip: 'Adicionar conteúdo',
      icon: const Icon(Icons.add_rounded),
      iconColor: colors.contentSecondary,
      onSelected: _handleAddAction,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: _AddAction.files,
          child: _AddMenuItem(
            icon: Icons.insert_drive_file_outlined,
            label: 'Arquivos',
          ),
        ),
        PopupMenuItem(
          value: _AddAction.connectors,
          child: _AddMenuItem(icon: Icons.hub_outlined, label: 'Conectores'),
        ),
      ],
    );
  }

  Widget _buildSendButton({required bool canSend}) => OrbitSendButton(
        key: const Key('send-button'),
        isGenerating: widget.isGenerating,
        onPressed: widget.isGenerating
            ? widget.onStop
            : canSend
                ? widget.onSend
                : null,
      );

  Widget _buildAttachments() {
    final colors = OrbitColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbitSpace.xs,
        OrbitSpace.xs,
        OrbitSpace.xs,
        OrbitSpace.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final name in widget.attachments)
              Padding(
                padding: const EdgeInsets.only(right: OrbitSpace.sm),
                child: InputChip(
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(name, overflow: TextOverflow.ellipsis),
                  ),
                  avatar: Icon(
                    Icons.attach_file,
                    size: OrbitSize.iconXs,
                    color: colors.contentSecondary,
                  ),
                  deleteButtonTooltipMessage: 'Remover $name',
                  onDeleted: () => widget.onRemoveAttachment(name),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompact({required bool canSend}) => Row(
        children: [
          _buildAddMenu(),
          const SizedBox(width: OrbitSpace.xs / 2),
          Expanded(
            child: KeyedSubtree(
              key: _fieldSubtreeKey,
              child: _buildField(compact: true),
            ),
          ),
          const SizedBox(width: OrbitSpace.xs / 2),
          Row(
            key: const Key('composer-inline-actions'),
            mainAxisSize: MainAxisSize.min,
            children: [_buildSendButton(canSend: canSend)],
          ),
        ],
      );

  Widget _buildExpanded({required bool canSend}) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.attachments.isNotEmpty) _buildAttachments(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrbitSpace.md,
              OrbitSpace.xs,
              OrbitSpace.md,
              0,
            ),
            child: KeyedSubtree(
              key: _fieldSubtreeKey,
              child: _buildField(compact: false),
            ),
          ),
          Row(
            key: const Key('composer-bottom-actions'),
            children: [
              _buildAddMenu(),
              const Spacer(),
              _buildSendButton(canSend: canSend),
            ],
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final focused = widget.focusNode.hasFocus;
    final fast = OrbitMotion.of(context, OrbitMotion.fast);
    final base = OrbitMotion.of(context, OrbitMotion.base);
    final radius = BorderRadius.circular(OrbitRadius.xl);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, child) {
        final hasDraft = value.text.trim().isNotEmpty;
        final hasContent = hasDraft || widget.attachments.isNotEmpty;

        final Border? border;
        if (widget.anonymous) {
          border = null; // O tracejado é pintado por cima.
        } else {
          // Em repouso: lineStrong (3,80:1 sobre a base, WCAG 1.4.11). O
          // hairline (1,46:1) deixava o limite do campo abaixo de 3:1.
          border = Border.all(
            color: focused ? colors.focusRing : colors.lineStrong,
            width: focused ? 1.5 : 1,
          );
        }

        return AnimatedContainer(
          key: const Key('composer'),
          duration: fast,
          curve: OrbitMotion.standard,
          padding: const EdgeInsets.all(OrbitSpace.xs / 2),
          decoration: BoxDecoration(
            color: widget.anonymous
                ? colors.eclipseContainer
                : colors.surfaceRaised,
            borderRadius: radius,
            border: border,
          ),
          child: CustomPaint(
            foregroundPainter: widget.anonymous
                ? OrbitDashedBorderPainter(
                    color: colors.eclipse,
                    radius: OrbitRadius.xl - OrbitSpace.xs / 2,
                  )
                : null,
            child: OrbitAnimatedSize(
              duration: base,
              curve: OrbitMotion.emphasized,
              alignment: Alignment.bottomCenter,
              child: hasContent
                  ? _buildExpanded(canSend: hasContent)
                  : _buildCompact(canSend: false),
            ),
          ),
        );
      },
    );
  }
}

class _AddMenuItem extends StatelessWidget {
  const _AddMenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Row(
      children: [
        Icon(icon, size: OrbitSize.iconSm, color: colors.contentSecondary),
        const SizedBox(width: OrbitSpace.md),
        Text(
          label,
          style: OrbitType.body.copyWith(color: colors.contentPrimary),
        ),
      ],
    );
  }
}

/// Botão circular de enviar/parar. Desenho de 40 dp, alvo de toque de 48 dp.
///
/// - Desabilitado: tom neutro (não há o que enviar).
/// - Pronto: âmbar (a única ação primária da tela).
/// - Gerando: claro com ícone de parar.
/// A cor muda em 150 ms e o toque escala para 0,96 (desligado com
/// "reduzir movimento").
class OrbitSendButton extends StatefulWidget {
  const OrbitSendButton({
    super.key,
    required this.isGenerating,
    required this.onPressed,
  });

  final bool isGenerating;
  final VoidCallback? onPressed;

  @override
  State<OrbitSendButton> createState() => _OrbitSendButtonState();
}

class _OrbitSendButtonState extends State<OrbitSendButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final enabled = widget.onPressed != null;
    final Color background;
    final Color foreground;
    if (widget.isGenerating) {
      background = colors.contentPrimary;
      foreground = colors.surfaceBase;
    } else if (enabled) {
      background = colors.accent;
      foreground = colors.onAccent;
    } else {
      background = colors.surfacePressed;
      foreground = colors.contentTertiary;
    }
    final reduced = OrbitMotion.reduced(context);

    return Listener(
      onPointerDown: enabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.96 : 1,
        duration: OrbitMotion.press,
        curve: OrbitMotion.standard,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: background),
          duration: OrbitMotion.of(context, OrbitMotion.fast),
          curve: OrbitMotion.standard,
          builder: (context, color, child) => IconButton(
            tooltip: widget.isGenerating ? 'Parar resposta' : 'Enviar mensagem',
            onPressed: widget.onPressed,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(OrbitSize.control),
              minimumSize: const Size.square(OrbitSize.control),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
              backgroundColor: color,
              disabledBackgroundColor: color,
              foregroundColor: foreground,
              disabledForegroundColor: foreground,
            ),
            icon: Icon(
              widget.isGenerating
                  ? Icons.stop_rounded
                  : Icons.arrow_upward_rounded,
              size: OrbitSize.iconSm + 2,
            ),
          ),
        ),
      ),
    );
  }
}
