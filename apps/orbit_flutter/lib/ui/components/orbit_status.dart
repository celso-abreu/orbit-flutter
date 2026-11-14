import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';
import 'orbit_dashed.dart';

/// Um item de [OrbitReadout].
class OrbitReadoutItem {
  const OrbitReadoutItem(this.text, {this.color, this.dot = false});

  final String text;

  /// Cor do texto; o padrão é `contentTertiary`.
  final Color? color;

  /// Ponto âmbar antes do texto ("ativo agora").
  final bool dot;
}

/// Leitura de estado em mono, CAIXA ALTA. No máximo uma por tela, sempre com
/// dados reais (onde fica o histórico, quantos conectores).
class OrbitReadout extends StatelessWidget {
  const OrbitReadout({
    super.key,
    required this.items,
    required this.semanticsLabel,
  });

  final List<OrbitReadoutItem> items;

  /// Frase completa para leitores de tela (a sigla visual não é lida).
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Wrap(
          spacing: OrbitSpace.lg,
          runSpacing: OrbitSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final item in items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.dot) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    item.text.toUpperCase(),
                    style: OrbitType.readout.copyWith(
                      color: item.color ?? colors.contentTertiary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Aviso persistente do modo anônimo ("eclipse"): ícone + texto em azul gelo.
/// Fica acima do composer enquanto o modo estiver ativo; é anunciado por
/// leitores de tela quando aparece.
class OrbitAnonymousBanner extends StatelessWidget {
  const OrbitAnonymousBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          OrbitSpace.sm,
          0,
          OrbitSpace.sm,
          OrbitSpace.sm,
        ),
        child: Row(
          children: [
            Icon(
              Icons.contrast,
              size: OrbitSize.iconXs + 2,
              color: colors.eclipse,
            ),
            const SizedBox(width: OrbitSpace.sm),
            Expanded(
              child: Text(
                'Modo anônimo ativado · esta conversa não será salva',
                style: OrbitType.label.copyWith(color: colors.eclipse),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alterna o modo anônimo. Desligado: ícone neutro. Ligado: pílula "Anônimo"
/// em azul gelo com contorno tracejado. Alvo de toque de 48 dp nos dois casos.
class OrbitAnonymousToggle extends StatelessWidget {
  const OrbitAnonymousToggle({
    super.key,
    required this.active,
    required this.onPressed,
  });

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    if (!active) {
      return IconButton(
        tooltip: 'Chat anônimo',
        onPressed: onPressed,
        icon: const Icon(Icons.contrast),
      );
    }
    final shape = BorderRadius.circular(OrbitRadius.pill);
    return Semantics(
      button: true,
      toggled: true,
      label: 'Chat anônimo',
      excludeSemantics: true,
      onTap: onPressed,
      child: Tooltip(
        message: 'Desativar chat anônimo',
        child: SizedBox(
          height: OrbitSize.touch,
          child: Center(
            child: Material(
              color: colors.eclipseContainer,
              borderRadius: shape,
              child: InkWell(
                borderRadius: shape,
                onTap: onPressed,
                child: CustomPaint(
                  foregroundPainter: OrbitDashedBorderPainter(
                    color: colors.eclipse,
                    radius: 16,
                    width: 1,
                    dash: 3,
                    gap: 3,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrbitSpace.sm + 2,
                      OrbitSpace.sm - 2,
                      OrbitSpace.md + 2,
                      OrbitSpace.sm - 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.contrast,
                          size: OrbitSize.iconXs + 2,
                          color: colors.eclipse,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Anônimo',
                          style: OrbitType.label.copyWith(
                            color: colors.eclipse,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
