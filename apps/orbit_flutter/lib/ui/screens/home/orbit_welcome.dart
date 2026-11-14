import 'package:flutter/material.dart';

import '../../components/orbit_mark.dart';
import '../../components/orbit_starter_list.dart';
import '../../components/orbit_status.dart';
import '../../theme/orbit_theme.dart';

/// Pontos de partida padrão do início. Só preenchem o composer.
const orbitDefaultStarters = <OrbitStarter>[
  OrbitStarter(
    label: 'Resumir um texto longo',
    prompt: 'Resuma o texto a seguir em tópicos curtos: ',
  ),
  OrbitStarter(
    label: 'Planejar minha semana',
    prompt: 'Ajude-me a planejar minha semana. Minhas prioridades são: ',
  ),
  OrbitStarter(
    label: 'Explicar um conceito',
    prompt: 'Explique de forma simples, com um exemplo, o conceito de ',
  ),
];

/// Estado vazio do Início.
///
/// Composição alinhada à esquerda. No celular fica ancorada embaixo, perto do
/// polegar e do composer; a partir de 600 dp (tablet/desktop) fica centrada na
/// vertical, porque ancorar embaixo deixava um vazio grande no topo. Mostra onde a conversa fica (leitura de estado com dados reais)
/// e, fora do modo anônimo, os pontos de partida.
class OrbitWelcome extends StatelessWidget {
  const OrbitWelcome({
    super.key,
    required this.anonymous,
    required this.connectedServices,
    required this.onStarter,
    this.starters = orbitDefaultStarters,
  });

  final bool anonymous;
  final int connectedServices;
  final ValueChanged<OrbitStarter> onStarter;
  final List<OrbitStarter> starters;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final connectors = switch (connectedServices) {
      0 => 'Nenhum conector',
      1 => '1 conector · leitura',
      _ => '$connectedServices conectores · leitura',
    };

    final readout = anonymous
        ? OrbitReadout(
            items: [
              OrbitReadoutItem('Não salva', color: colors.eclipse),
              const OrbitReadoutItem('Some ao fechar o app'),
            ],
            semanticsLabel: 'Esta conversa não será salva e some ao '
                'fechar o app.',
          )
        : OrbitReadout(
            items: [
              const OrbitReadoutItem('Histórico local', dot: true),
              OrbitReadoutItem(connectors),
            ],
            semanticsLabel: 'Histórico salvo neste aparelho. '
                '${connectedServices == 0 ? 'Nenhum conector' : connectors}.',
          );

    // Títulos já são grandes: limitamos a ampliação a 1,5× (como o
    // escalonamento não linear do Android 14). O corpo segue livre.
    Widget display(Widget child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: child,
        );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrbitMark(eclipse: anonymous),
        const SizedBox(height: OrbitSpace.xl),
        display(
          Semantics(
            header: true,
            child: Text(
              anonymous ? 'Conversa anônima.' : 'Pergunte o que quiser.',
              style: OrbitType.display.copyWith(color: colors.contentPrimary),
            ),
          ),
        ),
        display(
          Text(
            anonymous
                ? 'Nada será salvo no histórico.'
                : 'O histórico fica salvo neste aparelho.',
            style: OrbitType.display.copyWith(color: colors.contentTertiary),
          ),
        ),
        const SizedBox(height: OrbitSpace.lg),
        readout,
        if (!anonymous && starters.isNotEmpty) ...[
          const SizedBox(height: OrbitSpace.xxl),
          OrbitStarterList(starters: starters, onSelected: onStarter),
        ],
      ],
    );

    const padding = EdgeInsets.fromLTRB(
      OrbitSpace.xl,
      OrbitSpace.xxl,
      OrbitSpace.xl,
      OrbitSpace.xl,
    );
    final centered =
        OrbitBreakpoints.of(context) != OrbitWindowClass.compact;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - padding.vertical)
                .clamp(0.0, double.infinity),
          ),
          // Coluna de no máximo 720 dp, centrada na horizontal, com conteúdo
          // alinhado à esquerda.
          child: Align(
            alignment:
                centered ? Alignment.center : Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: OrbitSize.contentMax),
              child: SizedBox(width: double.infinity, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
