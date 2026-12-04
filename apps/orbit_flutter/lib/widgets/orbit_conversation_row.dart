import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../navigation/conversation_action.dart';

class OrbitConversationRow extends StatelessWidget {
  const OrbitConversationRow({
    super.key,
    required this.conversation,
    required this.selected,
    required this.onTap,
    required this.onAction,
  });

  final Conversation conversation;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<ConversationAction> onAction;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? OrbitAppleTokens.primaryLabel
        : OrbitAppleTokens.secondaryLabel;

    return Semantics(
      selected: selected,
      label: 'Conversa: ${conversation.title}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: OrbitAppleTokens.sidebarRowMinHeight,
        ),
        child: Material(
          color: selected
              ? OrbitAppleTokens.sidebarSelected
              : OrbitAppleTokens.sidebarSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            side: selected
                ? const BorderSide(
                    color: OrbitAppleTokens.sidebarSelectedBorder,
                  )
                : const BorderSide(color: OrbitAppleTokens.separator),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            highlightColor: OrbitAppleTokens.sidebarSurfacePressed,
            hoverColor: OrbitAppleTokens.sidebarSurfacePressed,
            focusColor: OrbitAppleTokens.sidebarSurfacePressed,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(
                left: 14,
                top: 8,
                bottom: 8,
                right: 4,
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(OrbitIcons.chat, size: 20, color: foreground),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      conversation.title,
                      style: OrbitAppleTokens.sidebarConversation.copyWith(
                        color: foreground,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Ações da conversa ${conversation.title}',
                    child: SizedBox(
                      width: OrbitAppleTokens.controlMinSize,
                      height: OrbitAppleTokens.controlMinSize,
                      child: PopupMenuButton<ConversationAction>(
                        tooltip: 'Ações da conversa',
                        padding: EdgeInsets.zero,
                        onSelected: onAction,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: ConversationAction.rename,
                            child: Text('Renomear'),
                          ),
                          PopupMenuItem(
                            value: ConversationAction.archive,
                            child: Text('Arquivar'),
                          ),
                          PopupMenuItem(
                            value: ConversationAction.delete,
                            child: Text('Excluir'),
                          ),
                        ],
                        child: const Center(
                          child: Icon(OrbitIcons.more, size: 22),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
