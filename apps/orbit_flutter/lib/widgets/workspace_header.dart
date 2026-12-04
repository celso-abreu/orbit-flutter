import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../navigation/conversation_action.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({
    super.key,
    required this.title,
    required this.conversation,
    required this.isWorkspaceScreen,
    required this.sidebarVisible,
    required this.onToggleSidebar,
    required this.onBack,
    required this.onConversationAction,
    this.isAnonymousChat = false,
    this.onToggleAnonymous,
    this.accountMenu,
  });

  final String title;
  final Conversation? conversation;
  final bool isWorkspaceScreen;
  final bool sidebarVisible;
  final VoidCallback onToggleSidebar;
  final VoidCallback onBack;
  final void Function(Conversation, ConversationAction) onConversationAction;
  final bool isAnonymousChat;
  final VoidCallback? onToggleAnonymous;
  final Widget? accountMenu;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: OrbitAppleTokens.separatorFor(context)),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: isWorkspaceScreen
                  ? sidebarVisible
                      ? 'Ocultar barra lateral'
                      : 'Mostrar barra lateral'
                  : 'Voltar',
              onPressed: isWorkspaceScreen ? onToggleSidebar : onBack,
              icon: Icon(
                isWorkspaceScreen ? OrbitIcons.sidebar : OrbitIcons.arrowBack,
                size: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: OrbitAppleTokens.usesLargeText(context) ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrbitAppleTokens.title3,
                ),
              ),
            ),
            if (conversation == null &&
                isWorkspaceScreen &&
                onToggleAnonymous != null)
              IconButton(
                key: const Key('anonymous-chat-button-desktop'),
                tooltip:
                    isAnonymousChat ? 'Desativar chat anônimo' : 'Chat anônimo',
                icon: Icon(
                  isAnonymousChat
                      ? OrbitIcons.incognitoActive
                      : OrbitIcons.incognito,
                  color: isAnonymousChat
                      ? const Color(0xFFFF9F0A)
                      : OrbitAppleTokens.secondaryLabel,
                ),
                onPressed: onToggleAnonymous,
              ),
            if (conversation != null)
              SizedBox(
                width: OrbitAppleTokens.controlMinSize,
                height: OrbitAppleTokens.controlMinSize,
                child: PopupMenuButton<ConversationAction>(
                  tooltip: 'Ações da conversa',
                  padding: EdgeInsets.zero,
                  onSelected: (action) =>
                      onConversationAction(conversation!, action),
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
                  child: const Center(child: Icon(OrbitIcons.more, size: 22)),
                ),
              ),
            if (accountMenu != null) accountMenu!,
          ],
        ),
      );
}
