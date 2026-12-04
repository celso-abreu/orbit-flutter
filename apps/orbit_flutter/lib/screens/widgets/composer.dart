import 'package:flutter/material.dart';

import '../../orbit_apple_tokens.dart';
import '../../orbit_icons.dart';
import '../../widgets/orbit_loading_indicator.dart';

enum ComposerAddAction { camera, gallery, files, connectors }

class OrbitComposer extends StatefulWidget {
  const OrbitComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.attachments,
    required this.isGenerating,
    required this.onAttach,
    required this.onVoiceInput,
    required this.onOpenConnectors,
    required this.onRemoveAttachment,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> attachments;
  final bool isGenerating;
  final VoidCallback onAttach;
  final VoidCallback onVoiceInput;
  final VoidCallback onOpenConnectors;
  final ValueChanged<String> onRemoveAttachment;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  State<OrbitComposer> createState() => _OrbitComposerState();
}

class _OrbitComposerState extends State<OrbitComposer> {
  final GlobalKey _fieldSubtreeKey = GlobalKey();

  void _handleAddAction(ComposerAddAction action) {
    switch (action) {
      case ComposerAddAction.files:
        widget.onAttach();
        return;
      case ComposerAddAction.connectors:
        widget.onOpenConnectors();
        return;
      case ComposerAddAction.camera:
        _showUnavailable('A captura pela câmera estará disponível em breve.');
        return;
      case ComposerAddAction.gallery:
        _showUnavailable('A seleção pela galeria estará disponível em breve.');
        return;
    }
  }

  void _showUnavailable(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildMessageField({required bool compact}) => Semantics(
        textField: true,
        label: 'Mensagem para o Orbit',
        child: TextField(
          key: const Key('composer-input'),
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: !widget.isGenerating,
          minLines: 1,
          maxLines: compact ? 1 : 6,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: OrbitAppleTokens.body.copyWith(
            height: 1.35,
            fontSize: 16,
            color: OrbitAppleTokens.primaryLabel,
          ),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: compact ? 'Fazer uma pergunta…' : 'Escreva sua mensagem…',
            filled: false,
            hintStyle: const TextStyle(
              color: OrbitAppleTokens.secondaryLabel,
              fontSize: 16,
              height: 1.35,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: compact ? 8 : 10,
            ),
          ),
        ),
      );

  Widget _buildRoundButton({
    Key? key,
    required String tooltip,
    required Widget icon,
    required VoidCallback? onPressed,
    bool emphasized = false,
  }) =>
      IconButton(
        key: key,
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size(40, 40),
          padding: EdgeInsets.zero,
          backgroundColor: emphasized
              ? OrbitAppleTokens.accent
              : OrbitAppleTokens.controlSurface,
          foregroundColor: emphasized
              ? OrbitAppleTokens.pageBackground
              : OrbitAppleTokens.primaryLabel,
          disabledBackgroundColor: OrbitAppleTokens.groupedSurface,
          disabledForegroundColor: OrbitAppleTokens.secondaryLabel,
          shape: const CircleBorder(),
        ),
        icon: icon,
      );

  Widget _buildAddMenu() => PopupMenuButton<ComposerAddAction>(
        key: const Key('composer-add-menu'),
        tooltip: 'Adicionar conteúdo',
        offset: const Offset(0, -210),
        elevation: 12,
        color: OrbitAppleTokens.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          side: const BorderSide(color: OrbitAppleTokens.separator),
        ),
        enabled: !widget.isGenerating,
        onSelected: _handleAddAction,
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: ComposerAddAction.camera,
            child: ComposerAddMenuItem(
              icon: OrbitIcons.camera,
              label: 'Câmera',
            ),
          ),
          PopupMenuItem(
            value: ComposerAddAction.gallery,
            child: ComposerAddMenuItem(
              icon: OrbitIcons.image,
              label: 'Galeria',
            ),
          ),
          PopupMenuItem(
            value: ComposerAddAction.files,
            child: ComposerAddMenuItem(
              icon: OrbitIcons.files,
              label: 'Arquivos',
            ),
          ),
          PopupMenuDivider(),
          PopupMenuItem(
            value: ComposerAddAction.connectors,
            child: ComposerAddMenuItem(
              icon: OrbitIcons.connectors,
              label: 'Conectores',
            ),
          ),
        ],
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: OrbitAppleTokens.controlSurface,
            shape: BoxShape.circle,
          ),
          child: const ExcludeSemantics(
            child: Icon(
              OrbitIcons.add,
              size: 22,
              color: OrbitAppleTokens.primaryLabel,
            ),
          ),
        ),
      );

  Widget _buildTrailingActions({
    required bool canSend,
    Key? key,
  }) {
    final sendAction = widget.isGenerating
        ? widget.onStop
        : canSend
            ? widget.onSend
            : null;
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isGenerating) ...[
          const OrbitLoadingIndicator(
            label: 'Gerando resposta',
            size: 16,
          ),
          const SizedBox(width: 12),
        ],
        _buildRoundButton(
          tooltip: 'Entrada por voz em breve',
          onPressed: widget.isGenerating ? null : widget.onVoiceInput,
          icon: const Icon(OrbitIcons.mic, size: 22),
        ),
        const SizedBox(width: 6),
        _buildRoundButton(
          key: const Key('send-button'),
          tooltip: widget.isGenerating ? 'Parar resposta' : 'Enviar mensagem',
          onPressed: sendAction,
          emphasized: sendAction != null,
          icon: Icon(
            widget.isGenerating ? OrbitIcons.stop : OrbitIcons.arrowUpward,
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentChips() => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final name in widget.attachments)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InputChip(
                    label: Text(name, overflow: TextOverflow.ellipsis),
                    avatar: const Icon(OrbitIcons.attachment, size: 18),
                    onDeleted: () => widget.onRemoveAttachment(name),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _buildCompactComposer({required bool canSend}) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAddMenu(),
          const SizedBox(width: 4),
          Expanded(
            child: KeyedSubtree(
              key: _fieldSubtreeKey,
              child: _buildMessageField(compact: true),
            ),
          ),
          const SizedBox(width: 4),
          _buildTrailingActions(
            canSend: canSend,
            key: const Key('composer-inline-actions'),
          ),
        ],
      );

  Widget _buildExpandedComposer({required bool canSend}) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.attachments.isNotEmpty) _buildAttachmentChips(),
          KeyedSubtree(
            key: _fieldSubtreeKey,
            child: _buildMessageField(compact: false),
          ),
          const SizedBox(height: 6),
          Row(
            key: const Key('composer-bottom-actions'),
            children: [
              _buildAddMenu(),
              const Spacer(),
              _buildTrailingActions(canSend: canSend),
            ],
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, child) {
              final hasDraft = value.text.trim().isNotEmpty;
              final isExpanded = hasDraft ||
                  widget.attachments.isNotEmpty ||
                  widget.isGenerating;
              final canSend = hasDraft || widget.attachments.isNotEmpty;
              final duration = OrbitAppleTokens.motionDuration(
                context,
                const Duration(milliseconds: 180),
              );

              return Container(
                key: const Key('composer'),
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                decoration: BoxDecoration(
                  color: OrbitAppleTokens.groupedSurface,
                  border: Border.all(color: OrbitAppleTokens.separator),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.32),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedSize(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  child: isExpanded
                      ? _buildExpandedComposer(canSend: canSend)
                      : _buildCompactComposer(canSend: canSend),
                ),
              );
            },
          ),
        ),
      );
}

class ComposerAddMenuItem extends StatelessWidget {
  const ComposerAddMenuItem(
      {super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 22,
                color: OrbitAppleTokens.secondaryLabel,
              ),
            ),
            const SizedBox(width: 14),
            Text(label, style: OrbitAppleTokens.body),
          ],
        ),
      );
}
