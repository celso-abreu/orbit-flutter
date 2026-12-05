import 'package:flutter/material.dart';

import '../models/llm_model.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../services/model_downloads.dart';

class ModelsPage extends StatefulWidget {
  const ModelsPage({
    super.key,
    required this.selectedModelId,
    required this.onSelect,
  });

  final String selectedModelId;
  final ValueChanged<LlmModel> onSelect;

  @override
  State<ModelsPage> createState() => _ModelsPageState();
}

class _ModelsPageState extends State<ModelsPage> {
  @override
  void initState() {
    super.initState();
    // Marca os cartões de modelos já baixados como concluídos.
    ModelDownloadManager.instance.prefetch();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            key: const Key('models-list'),
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
            children: [
              const Text(
                'GGUF Q4_K_M escolhidos para rodar bem no aparelho.',
                style: OrbitAppleTokens.secondaryBody,
              ),
              const SizedBox(height: 18),
              const _ModelStorageCard(),
              const SizedBox(height: 22),
              for (final tier in ModelTier.values) ...[
                _ModelTierSection(
                  tier: tier,
                  selectedModelId: widget.selectedModelId,
                  onSelect: widget.onSelect,
                ),
                const SizedBox(height: 24),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: OrbitAppleTokens.elevatedSurface,
                  borderRadius:
                      BorderRadius.circular(OrbitAppleTokens.controlRadius),
                  border: Border.all(
                    color: OrbitAppleTokens.separatorFor(context),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.memory,
                        size: 18,
                        color: OrbitAppleTokens.secondaryLabel,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Os modelos baixados respondem no chat 100% no aparelho — sem internet e sem conta. A escolha fica salva neste dispositivo. O download pode ser cancelado e retoma de onde parou se a conexão cair; também dá para copiar o link e usar o navegador ou o huggingface-cli.',
                        style: OrbitAppleTokens.footnote,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ModelTierSection extends StatelessWidget {
  const _ModelTierSection({
    required this.tier,
    required this.selectedModelId,
    required this.onSelect,
  });

  final ModelTier tier;
  final String selectedModelId;
  final ValueChanged<LlmModel> onSelect;

  @override
  Widget build(BuildContext context) {
    final models =
        kOrbitModelCatalog.where((model) => model.tier == tier).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              header: true,
              child: Text(tier.label, style: OrbitAppleTokens.sectionHeader),
            ),
            const SizedBox(width: 8),
            Text(
              '${models.length} modelos',
              style: OrbitAppleTokens.caption.copyWith(
                color: OrbitAppleTokens.tertiaryLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(tier.description, style: OrbitAppleTokens.footnote),
        const SizedBox(height: 10),
        for (final model in models) ...[
          _ModelCard(
            model: model,
            selected: model.id == selectedModelId,
            onTap: () => onSelect(model),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.model,
    required this.selected,
    required this.onTap,
  });

  final LlmModel model;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final meta = '${model.developer} · ${model.sizeLabel} · '
        '${kModelQuantizationLabel}';
    return Semantics(
      key: Key('model-card-${model.id}'),
      button: true,
      selected: selected,
      label: '${model.name}, $meta. ${model.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(
                color: selected
                    ? OrbitAppleTokens.accent
                    : OrbitAppleTokens.separatorFor(context),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        model.name,
                        style: OrbitAppleTokens.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (model.isRecommended) ...[
                      const SizedBox(width: 8),
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.star,
                          size: 16,
                          color: OrbitAppleTokens.secondaryLabel,
                        ),
                      ),
                    ],
                    if (selected) ...[
                      const SizedBox(width: 8),
                      const ExcludeSemantics(
                        child: Icon(
                          OrbitIcons.checkCircle,
                          size: 20,
                          color: OrbitAppleTokens.accent,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: OrbitAppleTokens.footnote.copyWith(
                    color: OrbitAppleTokens.secondaryLabel,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  model.description,
                  style: OrbitAppleTokens.subhead.copyWith(
                    color: OrbitAppleTokens.secondaryLabel,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<ModelDownloadState>(
                  valueListenable:
                      ModelDownloadManager.instance.listenable(model.id),
                  builder: (context, state, _) => _ModelDownloadControls(
                    model: model,
                    state: state,
                    selected: selected,
                    onUse: onTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

class _ModelDownloadControls extends StatelessWidget {
  const _ModelDownloadControls({
    required this.model,
    required this.state,
    required this.selected,
    required this.onUse,
  });

  final LlmModel model;
  final ModelDownloadState state;
  final bool selected;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ModelDownloadStatus.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: state.progress),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _downloadProgressLabel(state),
                    style: OrbitAppleTokens.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: Key('model-download-cancel-${model.id}'),
                  tooltip: 'Cancelar download',
                  iconSize: 18,
                  onPressed: () =>
                      ModelDownloadManager.instance.cancel(model.id),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ],
        );
      case ModelDownloadStatus.completed:
        return Row(
          children: [
            const Icon(
              Icons.check_circle,
              size: 18,
              color: OrbitAppleTokens.accent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Baixado no aparelho · ${formatDownloadSize(state.totalBytes)}',
                style: OrbitAppleTokens.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!selected)
              TextButton.icon(
                key: Key('model-use-${model.id}'),
                onPressed: onUse,
                icon: const Icon(Icons.auto_awesome, size: 15),
                label: const Text('Usar no chat'),
              ),
            IconButton(
              key: Key('model-download-remove-${model.id}'),
              tooltip: 'Remover download',
              iconSize: 18,
              onPressed: () => ModelDownloadManager.instance.remove(model),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        );
      case ModelDownloadStatus.error:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 18,
              color: OrbitAppleTokens.destructive,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.errorMessage ?? 'Falha no download.',
                style: OrbitAppleTokens.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              key: Key('model-download-retry-${model.id}'),
              tooltip: 'Tentar novamente',
              iconSize: 18,
              onPressed: () => ModelDownloadManager.instance.start(model),
              icon: const Icon(Icons.refresh),
            ),
          ],
        );
      case ModelDownloadStatus.idle:
        return FilledButton.icon(
          key: Key('model-download-${model.id}'),
          onPressed: () => ModelDownloadManager.instance.start(model),
          icon: const Icon(Icons.download, size: 18),
          label: const Text('Baixar'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(38),
            visualDensity: VisualDensity.compact,
          ),
        );
    }
  }
}

String _downloadProgressLabel(ModelDownloadState state) {
  final received = formatDownloadSize(state.receivedBytes);
  final total = state.totalBytes > 0
      ? ' de ${formatDownloadSize(state.totalBytes)}'
      : '';
  final percent = state.progress != null
      ? ' · ${(state.progress! * 100).toStringAsFixed(0)}%'
      : '';
  final speed = state.bytesPerSecond > 0
      ? ' · ${formatDownloadSize(state.bytesPerSecond.round())}/s'
      : '';
  return '$received$total$percent$speed';
}

/// Cartão-resumo do espaço que os modelos baixados ocupam no aparelho.
class _ModelStorageCard extends StatelessWidget {
  const _ModelStorageCard();

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<DownloadOverview>(
        valueListenable: ModelDownloadManager.instance.overview,
        builder: (context, overview, _) {
          final catalogBytes = kOrbitModelCatalog.fold<int>(
            0,
            (sum, model) => sum + _modelSizeBytes(model),
          );
          final fraction = catalogBytes > 0
              ? (overview.downloadedBytes / catalogBytes).clamp(0.0, 1.0)
              : 0.0;
          final summary = overview.downloadedCount == 0
              ? 'Nenhum modelo baixado — baixe um para a IA responder no aparelho.'
              : '${overview.downloadedCount} de ${kOrbitModelCatalog.length} modelos · ${formatDownloadSize(overview.downloadedBytes)} no aparelho';
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(
                color: OrbitAppleTokens.separatorFor(context),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary,
                        style: OrbitAppleTokens.subhead,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}



/// Botão circular da barra superior: mesma linguagem dos círculos do
/// composer (alvo de 44pt, superfície tonal e contorno).
Widget _buildTopBarButton({
  Key? key,
  required String tooltip,
  required Widget icon,
  VoidCallback? onPressed,
  bool active = false,
}) =>
    IconButton(
      key: key,
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(
          OrbitAppleTokens.controlMinSize,
          OrbitAppleTokens.controlMinSize,
        ),
        padding: EdgeInsets.zero,
        backgroundColor: active
            ? OrbitAppleTokens.warning
            : OrbitAppleTokens.composerControl,
        foregroundColor: active
            ? Colors.black
            : OrbitAppleTokens.composerControlForeground,
        shape: const CircleBorder(),
        side: BorderSide(
          color: active
              ? OrbitAppleTokens.warning
              : OrbitAppleTokens.composerControlBorder,
          width: active ? 2 : 1,
        ),
      ),
      icon: icon,
    );


/// Interpreta o [LlmModel.sizeLabel] ('533 MB', '1,9 GB') em bytes.
int _modelSizeBytes(LlmModel model) {
  final match = RegExp(r'([\d.,]+)\s*(MB|GB)').firstMatch(model.sizeLabel);
  if (match == null) return 0;
  final value = double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 0;
  final unit = match.group(2) == 'GB' ? 1024 * 1024 * 1024 : 1024 * 1024;
  return (value * unit).round();
}
