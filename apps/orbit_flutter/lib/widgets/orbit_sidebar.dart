import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/conversation.dart';
import '../navigation/orbit_destination.dart';
import '../navigation/conversation_action.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../services/orbit_auth_service.dart';
import 'orbit_conversation_row.dart';
import 'orbit_sidebar_nav_button.dart';

class OrbitSidebar extends StatefulWidget {
  const OrbitSidebar({
    super.key,
    required this.conversations,
    required this.selectedConversationId,
    required this.page,
    required this.authUser,
    required this.isGuest,
    required this.onNewChat,
    required this.onSelectConversation,
    required this.onSelectPage,
    required this.onConversationAction,
  });

  final List<Conversation> conversations;
  final String? selectedConversationId;
  final OrbitDestination page;
  final OrbitAuthUser? authUser;
  final bool isGuest;
  final VoidCallback onNewChat;
  final ValueChanged<Conversation> onSelectConversation;
  final ValueChanged<OrbitDestination> onSelectPage;
  final void Function(Conversation, ConversationAction) onConversationAction;

  @override
  State<OrbitSidebar> createState() => _OrbitSidebarState();
}

class _OrbitSidebarState extends State<OrbitSidebar> {
  final _searchController = TextEditingController();
  bool _searchVisible = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeDrawer() {
    if (MediaQuery.sizeOf(context).width < 900) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.conversations
        .where((item) => item.title.toLowerCase().contains(query))
        .toList();
    final accountLabel =
        widget.authUser?.email ??
        widget.authUser?.displayName ??
        (widget.isGuest ? 'Convidado' : 'Demonstração local');
    final usesExpandedHeader = MediaQuery.textScalerOf(context).scale(20) > 26;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.blur_circular,
            size: 26,
            color: OrbitAppleTokens.accent,
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          header: true,
          child: const Text('Orbit', style: OrbitAppleTokens.title),
        ),
      ],
    );
    // Atalhos ficam na MESMA linha da marca "Orbit" (nunca em uma linha
    // separada), um por função: buscar, modelos, conectores e novo chat.
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SidebarQuickAction(
          tooltip: _searchVisible ? 'Fechar busca' : 'Buscar conversas',
          icon: OrbitIcons.search,
          selected: _searchVisible,
          onTap: () => setState(() {
            _searchVisible = !_searchVisible;
            if (!_searchVisible) _searchController.clear();
          }),
        ),
        _SidebarQuickAction(
          tooltip: 'Modelos de IA',
          icon: LucideIcons.cpu,
          selected: widget.page == OrbitDestination.models,
          onTap: () {
            widget.onSelectPage(OrbitDestination.models);
            _closeDrawer();
          },
        ),
        _SidebarQuickAction(
          tooltip: 'Abrir conectores',
          icon: OrbitIcons.connectors,
          selected: widget.page == OrbitDestination.connectors,
          onTap: () {
            widget.onSelectPage(OrbitDestination.connectors);
            _closeDrawer();
          },
        ),
        _SidebarQuickAction(
          tooltip: 'Iniciar novo chat',
          icon: OrbitIcons.newChat,
          onTap: () {
            widget.onNewChat();
            _closeDrawer();
          },
        ),
      ],
    );

    return ColoredBox(
      color: OrbitAppleTokens.sidebarBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: usesExpandedHeader
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      brand,
                      const SizedBox(height: 4),
                      Align(alignment: Alignment.centerRight, child: actions),
                    ],
                  )
                : Row(
                    children: [
                      brand,
                      const SizedBox(width: 4),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: actions,
                        ),
                      ),
                    ],
                  ),
          ),
          if (_searchVisible)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Semantics(
                textField: true,
                label: 'Buscar conversas',
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: OrbitAppleTokens.callout,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar conversas',
                    hintStyle: OrbitAppleTokens.secondaryBody,
                    prefixIcon: const ExcludeSemantics(
                      child: Icon(
                        OrbitIcons.search,
                        size: 20,
                        color: OrbitAppleTokens.secondaryLabel,
                      ),
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () => setState(_searchController.clear),
                      icon: const Icon(OrbitIcons.close, size: 20),
                    ),
                    filled: true,
                    fillColor: OrbitAppleTokens.sidebarSurface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        OrbitAppleTokens.controlRadius,
                      ),
                      borderSide: const BorderSide(
                        color: OrbitAppleTokens.separator,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        OrbitAppleTokens.controlRadius,
                      ),
                      borderSide: const BorderSide(
                        color: OrbitAppleTokens.accent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          OrbitSidebarNavButton(
            icon: OrbitIcons.chat,
            label: 'Início',
            selected:
                widget.page == OrbitDestination.home &&
                widget.selectedConversationId == null,
            onTap: () {
              widget.onNewChat();
              _closeDrawer();
            },
          ),
          OrbitSidebarNavButton(
            icon: LucideIcons.cpu,
            label: 'Modelos',
            selected: widget.page == OrbitDestination.models,
            onTap: () {
              widget.onSelectPage(OrbitDestination.models);
              _closeDrawer();
            },
          ),
          OrbitSidebarNavButton(
            icon: OrbitIcons.connectors,
            label: 'Conectores',
            selected: widget.page == OrbitDestination.connectors,
            onTap: () {
              widget.onSelectPage(OrbitDestination.connectors);
              _closeDrawer();
            },
          ),
          OrbitSidebarNavButton(
            icon: OrbitIcons.archive,
            label: 'Arquivados',
            selected: widget.page == OrbitDestination.archives,
            onTap: () {
              widget.onSelectPage(OrbitDestination.archives);
              _closeDrawer();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Semantics(
              header: true,
              child: const Text(
                'Recentes',
                style: OrbitAppleTokens.sectionHeader,
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        query.isEmpty
                            ? 'Seus chats aparecerão aqui'
                            : 'Nenhum chat encontrado',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.subhead,
                      ),
                    ),
                  )
                : Scrollbar(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final conversation = filtered[index];
                        return OrbitConversationRow(
                          conversation: conversation,
                          selected:
                              conversation.id == widget.selectedConversationId,
                          onTap: () {
                            widget.onSelectConversation(conversation);
                            _closeDrawer();
                          },
                          onAction: (action) =>
                              widget.onConversationAction(conversation, action),
                        );
                      },
                    ),
                  ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: OrbitAppleTokens.separator,
          ),
          Semantics(
            label: 'Perfil: $accountLabel',
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: OrbitAppleTokens.sidebarSurface,
                    child: ExcludeSemantics(
                      child: Icon(
                        OrbitIcons.person,
                        size: 20,
                        color: OrbitAppleTokens.primaryLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      accountLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrbitAppleTokens.subhead,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Atalho compacto ao lado da marca na sidebar.
///
/// Mantém alvo de toque de 44×44 (mínimo acessível) sem ocupar uma linha
/// própria, como pedido para a barra lateral.
class _SidebarQuickAction extends StatelessWidget {
  const _SidebarQuickAction({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      label: tooltip,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            size: 21,
            color: selected
                ? OrbitAppleTokens.accent
                : OrbitAppleTokens.secondaryLabel,
          ),
        ),
      ),
    ),
  );
}
