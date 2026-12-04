import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../widgets/orbit_empty_state.dart';
import '../widgets/orbit_page_intro.dart';
import '../widgets/orbit_screen_scaffold.dart';
import '../widgets/orbit_service_icon.dart';
import '../widgets/orbit_surface_card.dart';

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key,
    required this.conversations,
    required this.onRestore,
    required this.onDelete,
  });

  final List<Conversation> conversations;
  final ValueChanged<Conversation> onRestore;
  final ValueChanged<Conversation> onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final sevenDaysAgo = today.subtract(const Duration(days: 7));
    final groups = <String, List<Conversation>>{
      'Hoje': [],
      'Últimos 7 dias': [],
      'Anteriores': [],
    };
    for (final conversation in conversations) {
      final updatedDate = DateUtils.dateOnly(conversation.updatedAt);
      final title = updatedDate == today
          ? 'Hoje'
          : updatedDate.isAfter(sevenDaysAgo)
              ? 'Últimos 7 dias'
              : 'Anteriores';
      groups[title]!.add(conversation);
    }

    return OrbitScreenScaffold(
      children: [
            const OrbitPageIntro(
              title: 'Conversas arquivadas',
              description:
                  'Guarde conversas fora da lista principal e restaure-as quando precisar.',
            ),
            if (conversations.isEmpty)
              const ArchiveEmptyState()
            else
              for (final entry in groups.entries)
                if (entry.value.isNotEmpty) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      entry.key,
                      style: OrbitAppleTokens.sectionHeader,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final conversation in entry.value) ...[
                    ArchiveConversationRow(
                      conversation: conversation,
                      onRestore: () => onRestore(conversation),
                      onDelete: () => onDelete(conversation),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 12),
                ],
      ],
    );
  }

}

class ArchiveEmptyState extends StatelessWidget {
  const ArchiveEmptyState({super.key});

  @override
  Widget build(BuildContext context) => const OrbitSurfaceCard(
        padding: EdgeInsets.all(24),
        child: OrbitEmptyState(
          icon: OrbitIcons.archive,
          title: 'Nenhuma conversa arquivada.',
          message: 'As conversas arquivadas aparecerão aqui.',
        ),
      );
}

class ArchiveConversationRow extends StatelessWidget {
  const ArchiveConversationRow({
    super.key,
    required this.conversation,
    required this.onRestore,
    required this.onDelete,
  });

  final Conversation conversation;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final actions = Wrap(
      spacing: 4,
      children: [
        Semantics(
          button: true,
          label: 'Restaurar conversa ${conversation.title}',
          child: IconButton(
            tooltip: 'Restaurar conversa',
            onPressed: onRestore,
            icon: const Icon(OrbitIcons.unarchive),
          ),
        ),
        Semantics(
          button: true,
          label: 'Excluir conversa ${conversation.title}',
          child: IconButton(
            tooltip: 'Excluir conversa',
            color: OrbitAppleTokens.destructive,
            onPressed: onDelete,
            icon: const Icon(OrbitIcons.delete),
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label: '${conversation.title}, ${conversation.turns.length} mensagens',
      child: OrbitSurfaceCard(
        minHeight: OrbitAppleTokens.listRowMinHeight,
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: OrbitAppleTokens.usesLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ArchiveConversationDetails(conversation: conversation),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: actions),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child:
                        ArchiveConversationDetails(conversation: conversation),
                  ),
                  const SizedBox(width: 8),
                  actions,
                ],
              ),
      ),
    );
  }
}

class ArchiveConversationDetails extends StatelessWidget {
  const ArchiveConversationDetails({
    super.key, required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OrbitServiceIcon(icon: OrbitIcons.archive),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(conversation.title, style: OrbitAppleTokens.headline),
                const SizedBox(height: 3),
                Text(
                  '${conversation.turns.length} mensagens',
                  style: OrbitAppleTokens.subhead,
                ),
              ],
            ),
          ),
        ],
      );
}
