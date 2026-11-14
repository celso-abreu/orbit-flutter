import 'package:flutter/material.dart';

import '../../../models/conversation.dart';
import '../../components/orbit_list.dart';
import '../../components/orbit_recency.dart';
import '../../theme/orbit_theme.dart';

/// Arquivadas (Etapa 6b).
///
/// * Um título só (na barra do app); sem ícone decorativo por linha (C4, C6).
/// * Mesmos períodos de Recentes ([groupByRecency]) (N5).
/// * "Restaurar" fica na linha e **não** tira a pessoa desta tela; o shell
///   mostra "Conversa restaurada · Abrir" (N3).
/// * Tocar na linha abre uma prévia somente leitura com "Restaurar e abrir" e
///   "Excluir" (N4): ler uma arquivada passa a ser uma escolha explícita.
class OrbitArchivePage extends StatelessWidget {
  const OrbitArchivePage({
    super.key,
    required this.conversations,
    required this.onRestore,
    required this.onRestoreAndOpen,
    required this.onDelete,
  });

  final List<Conversation> conversations;
  final ValueChanged<Conversation> onRestore;
  final ValueChanged<Conversation> onRestoreAndOpen;
  final ValueChanged<Conversation> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final groups = groupByRecency(conversations);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: OrbitSize.contentMax),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OrbitSpace.lg,
            OrbitSpace.sm,
            OrbitSpace.lg,
            OrbitSpace.xxxl,
          ),
          children: [
            if (conversations.isEmpty)
              OrbitEmptyState(
                title: 'Nenhuma conversa arquivada',
                message: 'Arquive uma conversa pelo menu ⋯ para tirá-la de '
                    'Recentes sem apagar. Ela fica guardada aqui até você '
                    'restaurar ou excluir.',
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrbitSpace.xs,
                ),
                child: Text(
                  'Fora de Recentes, mas guardadas neste aparelho.',
                  style:
                      OrbitType.body.copyWith(color: colors.contentSecondary),
                ),
              ),
              for (final group in groups) ...[
                const SizedBox(height: OrbitSpace.xxl),
                OrbitSectionLabel(group.key),
                OrbitListGroup(
                  children: [
                    for (final conversation in group.value)
                      _ArchiveRow(
                        conversation: conversation,
                        onOpen: () => _showPreview(context, conversation),
                        onRestore: () => onRestore(conversation),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showPreview(
    BuildContext context,
    Conversation conversation,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ArchivePreview(conversation: conversation),
    );
    switch (action) {
      case 'open':
        onRestoreAndOpen(conversation);
      case 'delete':
        onDelete(conversation);
    }
  }
}

String _details(Conversation conversation) {
  final count = conversation.turns.length;
  final messages = count == 1 ? '1 pergunta' : '$count perguntas';
  return '${orbitShortDate(conversation.updatedAt)} · $messages';
}

class _ArchiveRow extends StatelessWidget {
  const _ArchiveRow({
    required this.conversation,
    required this.onOpen,
    required this.onRestore,
  });

  final Conversation conversation;
  final VoidCallback onOpen;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final details = _details(conversation);
    return OrbitListRow(
      title: conversation.title,
      subtitle: details,
      titleMaxLines: 2,
      semanticLabel: 'Arquivada: ${conversation.title}. $details. '
          'Toque para ver a prévia.',
      onTap: onOpen,
      stackTrailingOnLargeText: true,
      trailing: TextButton(
        onPressed: onRestore,
        child: Text(
          'Restaurar',
          semanticsLabel: 'Restaurar ${conversation.title}',
        ),
      ),
    );
  }
}

/// Prévia somente leitura de uma conversa arquivada.
class _ArchivePreview extends StatelessWidget {
  const _ArchivePreview({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final turns = conversation.turns;
    final shown = turns.length > 3 ? turns.sublist(turns.length - 3) : turns;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            OrbitSpace.xl,
            0,
            OrbitSpace.xl,
            OrbitSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  conversation.title,
                  style: OrbitType.title.copyWith(
                    color: colors.contentPrimary,
                  ),
                ),
              ),
              const SizedBox(height: OrbitSpace.xs),
              Text(
                'Arquivada · ${_details(conversation)}',
                style: OrbitType.caption.copyWith(
                  color: colors.contentSecondary,
                ),
              ),
              if (turns.length > shown.length) ...[
                const SizedBox(height: OrbitSpace.lg),
                Text(
                  'Mostrando as 3 últimas perguntas.',
                  style: OrbitType.caption.copyWith(
                    color: colors.contentTertiary,
                  ),
                ),
              ],
              for (final turn in shown) ...[
                const SizedBox(height: OrbitSpace.lg),
                Text(
                  turn.prompt,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: OrbitType.body.copyWith(
                    color: colors.contentPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (turn.response.isNotEmpty) ...[
                  const SizedBox(height: OrbitSpace.xs),
                  Text(
                    turn.response,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: OrbitType.body.copyWith(
                      color: colors.contentSecondary,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: OrbitSpace.xxl),
              FilledButton(
                onPressed: () => Navigator.of(context).pop('open'),
                child: const Text('Restaurar e abrir'),
              ),
              const SizedBox(height: OrbitSpace.sm),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: colors.danger),
                onPressed: () => Navigator.of(context).pop('delete'),
                child: const Text('Excluir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
