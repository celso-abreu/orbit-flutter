import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';
import 'orbit_mark.dart';

/// Mensagem de quem usa o app: balão em `surfaceOverlay`, à direita, com o
/// canto inferior direito menor ("cauda" discreta).
class OrbitUserMessage extends StatelessWidget {
  const OrbitUserMessage({
    super.key,
    required this.text,
    this.attachments = const [],
  });

  final String text;
  final List<String> attachments;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FractionallySizedBox(
        widthFactor: 0.86,
        alignment: AlignmentDirectional.centerEnd,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 560),
            padding: const EdgeInsets.symmetric(
              horizontal: OrbitSpace.lg,
              vertical: OrbitSpace.md,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceOverlay,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(OrbitRadius.lg),
                topEnd: Radius.circular(OrbitRadius.lg),
                bottomStart: Radius.circular(OrbitRadius.lg),
                bottomEnd: Radius.circular(6),
              ).resolve(Directionality.of(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: OrbitType.body.copyWith(color: colors.contentPrimary),
                ),
                if (attachments.isNotEmpty) ...[
                  const SizedBox(height: OrbitSpace.sm),
                  Wrap(
                    spacing: OrbitSpace.sm,
                    runSpacing: OrbitSpace.xs,
                    children: [
                      for (final name in attachments)
                        _AttachmentTag(name: name),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentTag extends StatelessWidget {
  const _AttachmentTag({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Semantics(
      label: 'Anexo: $name',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(
          horizontal: OrbitSpace.sm,
          vertical: OrbitSpace.xs,
        ),
        decoration: BoxDecoration(
          color: colors.surfacePressed,
          borderRadius: BorderRadius.circular(OrbitRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.attach_file,
              size: OrbitSize.iconXs,
              color: colors.contentSecondary,
            ),
            const SizedBox(width: OrbitSpace.xs),
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: OrbitType.caption.copyWith(
                  color: colors.contentSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Resposta do Orbit: sem balão e sem avatar repetido, na medida de leitura
/// (~70 caracteres). Durante a geração, o arco de [OrbitActivity] fica no fim
/// do texto: é o **único** indicador de carregamento da tela.
class OrbitAssistantMessage extends StatelessWidget {
  const OrbitAssistantMessage({
    super.key,
    required this.text,
    required this.time,
    this.isGenerating = false,
  });

  final String text;
  final DateTime time;
  final bool isGenerating;

  static String _clock(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final reading = OrbitType.reading.copyWith(color: colors.contentPrimary);
    final activity = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: text.isEmpty ? 0 : OrbitSpace.sm,
        ),
        child: const OrbitActivity(),
      ),
    );

    final Widget body;
    if (text.isEmpty && !isGenerating) {
      body = Text(
        'Resposta interrompida.',
        style: reading.copyWith(color: colors.contentTertiary),
      );
    } else if (isGenerating) {
      body = Text.rich(
        TextSpan(text: text, children: [activity]),
        style: reading,
      );
    } else {
      body = Text(text, style: reading);
    }

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: OrbitSize.readingMeasure),
        child: Semantics(
          liveRegion: isGenerating,
          label: isGenerating ? 'Gerando resposta' : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orbit · ${_clock(time)}',
                style: OrbitType.caption.copyWith(
                  color: colors.contentTertiary,
                ),
              ),
              const SizedBox(height: OrbitSpace.sm),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
