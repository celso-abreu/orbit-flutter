import 'package:flutter/material.dart';

import '../../../models/conversation.dart';
import '../../components/orbit_list.dart';
import '../../components/orbit_mark.dart';
import '../../components/orbit_recency.dart';
import '../../theme/orbit_theme.dart';
import '../../navigation/orbit_page.dart';

/// Ações do menu de uma conversa (valores usados por `_handleConversationAction`).
const orbitConversationMenu = <PopupMenuEntry<String>>[
  PopupMenuItem(value: 'rename', child: Text('Renomear')),
  PopupMenuItem(value: 'archive', child: Text('Arquivar')),
  PopupMenuItem(value: 'delete', child: Text('Excluir')),
];

/// Barra lateral completa: gaveta no celular e no tablet, painel fixo no
/// desktop.
///
/// Uma entrada por destino (auditoria N1): "Nova conversa", "Conectores" e
/// "Arquivadas" aparecem só aqui (e no rail, que é a versão recolhida desta
/// mesma barra). Recentes ficam agrupadas por período (N5). O rodapé é o
/// menu da conta (N2). Separação por tom, sem contornos (C1).
class OrbitSidebar extends StatefulWidget {
  const OrbitSidebar({
    super.key,
    required this.conversations,
    required this.selectedConversationId,
    required this.page,
    required this.onNewChat,
    required this.onSelectConversation,
    required this.onSelectPage,
    required this.onConversationAction,
    required this.footer,
  });

  final List<Conversation> conversations;
  final String? selectedConversationId;
  final OrbitPage page;
  final VoidCallback onNewChat;
  final ValueChanged<Conversation> onSelectConversation;
  final ValueChanged<OrbitPage> onSelectPage;
  final void Function(Conversation, String) onConversationAction;

  /// Menu da conta (ou rótulo estático quando não há autenticação).
  final Widget footer;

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

  /// Fecha a gaveta (se for gaveta) depois de navegar.
  void _then(VoidCallback action) {
    action();
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold != null && scaffold.isDrawerOpen) scaffold.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.conversations
        .where((item) => item.title.toLowerCase().contains(query))
        .toList();
    final groups = groupByRecency(filtered);
    final onHome =
        widget.page == OrbitPage.home && widget.selectedConversationId == null;

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbitSpace.xl,
        OrbitSpace.md,
        OrbitSpace.xs,
        OrbitSpace.sm,
      ),
      child: Row(
        children: [
          const OrbitMark(size: 24),
          const SizedBox(width: OrbitSpace.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'Orbit',
                style: OrbitType.headline.copyWith(
                  color: colors.contentPrimary,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: _searchVisible ? 'Fechar busca' : 'Buscar conversas',
            color: colors.contentSecondary,
            onPressed: () => setState(() {
              _searchVisible = !_searchVisible;
              if (!_searchVisible) _searchController.clear();
            }),
            icon: Icon(_searchVisible ? Icons.close : Icons.search),
          ),
        ],
      ),
    );

    final search = Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbitSpace.md,
        0,
        OrbitSpace.md,
        OrbitSpace.sm,
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        style: OrbitType.body.copyWith(color: colors.contentPrimary),
        decoration: InputDecoration(
          hintText: 'Buscar conversas',
          fillColor: colors.surfacePressed,
          prefixIcon: Icon(
            Icons.search,
            size: OrbitSize.iconSm,
            color: colors.contentTertiary,
          ),
        ),
      ),
    );

    Widget destination({
      required IconData icon,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) =>
        _SidebarItem(
          child: OrbitListRow(
            title: label,
            selected: selected,
            dense: true,
            leading: Icon(
              icon,
              size: OrbitSize.iconSm,
              color: selected ? colors.contentPrimary : colors.contentSecondary,
            ),
            padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.md),
            onTap: () => _then(onTap),
          ),
        );

    final recents = <Widget>[
      const OrbitSectionLabel(
        'Recentes',
        padding: EdgeInsets.fromLTRB(
          OrbitSpace.xl,
          OrbitSpace.xxl,
          OrbitSpace.xl,
          OrbitSpace.xs,
        ),
      ),
      if (filtered.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OrbitSpace.xl,
            vertical: OrbitSpace.sm,
          ),
          child: Text(
            query.isEmpty
                ? 'Seus chats aparecerão aqui'
                : 'Nenhuma conversa encontrada',
            style: OrbitType.label.copyWith(color: colors.contentTertiary),
          ),
        )
      else
        for (final group in groups) ...[
          OrbitSectionLabel(
            group.key,
            subtle: true,
            padding: const EdgeInsets.fromLTRB(
              OrbitSpace.xl,
              OrbitSpace.md,
              OrbitSpace.xl,
              OrbitSpace.xs,
            ),
          ),
          for (final conversation in group.value)
            _SidebarItem(
              child: OrbitListRow(
                title: conversation.title,
                selected: conversation.id == widget.selectedConversationId,
                dense: true,
                semanticLabel: 'Conversa: ${conversation.title}',
                padding: const EdgeInsets.only(left: OrbitSpace.md),
                onTap: () =>
                    _then(() => widget.onSelectConversation(conversation)),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Ações da conversa ${conversation.title}',
                  iconColor: colors.contentTertiary,
                  icon: const Icon(Icons.more_horiz, size: OrbitSize.iconSm),
                  // Fecha a gaveta: o snackbar "Desfazer" e os diálogos
                  // ficariam atrás do scrim.
                  onSelected: (action) => _then(
                    () => widget.onConversationAction(conversation, action),
                  ),
                  itemBuilder: (context) => orbitConversationMenu,
                ),
              ),
            ),
        ],
    ];

    return ColoredBox(
      color: colors.surfaceRaised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (_searchVisible) search,
          Expanded(
            child: Scrollbar(
              child: ListView(
                padding: const EdgeInsets.only(bottom: OrbitSpace.md),
                children: [
                  destination(
                    icon: Icons.add,
                    label: 'Nova conversa',
                    selected: onHome,
                    onTap: widget.onNewChat,
                  ),
                  destination(
                    icon: Icons.hub_outlined,
                    label: 'Conectores',
                    selected: widget.page == OrbitPage.connectors,
                    onTap: () => widget.onSelectPage(OrbitPage.connectors),
                  ),
                  destination(
                    icon: Icons.inventory_2_outlined,
                    label: 'Arquivadas',
                    selected: widget.page == OrbitPage.archives,
                    onTap: () => widget.onSelectPage(OrbitPage.archives),
                  ),
                  ...recents,
                ],
              ),
            ),
          ),
          widget.footer,
        ],
      ),
    );
  }
}

/// Recuo lateral + cantos arredondados para a seleção virar uma "pílula".
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.sm),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(OrbitRadius.md),
          child: child,
        ),
      );
}

/// Rodapé da barra lateral quando não há serviço de autenticação
/// (demonstração local): só informa, não é clicável.
class OrbitSidebarStaticFooter extends StatelessWidget {
  const OrbitSidebarStaticFooter({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Semantics(
      label: 'Perfil: $label',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OrbitSpace.lg,
            vertical: OrbitSpace.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.surfacePressed,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline,
                  size: OrbitSize.iconSm,
                  color: colors.contentPrimary,
                ),
              ),
              const SizedBox(width: OrbitSpace.md),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrbitType.label.copyWith(
                    color: colors.contentSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
