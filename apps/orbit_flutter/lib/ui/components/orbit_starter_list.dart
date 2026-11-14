import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';

/// Ponto de partida: o rótulo exibido e o texto que vai para o composer.
class OrbitStarter {
  const OrbitStarter({required this.label, required this.prompt});

  final String label;
  final String prompt;
}

/// Pontos de partida do início, como **linhas** (não cards).
///
/// Tocar só preenche o composer; nada é enviado sem a pessoa confirmar.
class OrbitStarterList extends StatelessWidget {
  const OrbitStarterList({
    super.key,
    required this.starters,
    required this.onSelected,
  });

  final List<OrbitStarter> starters;
  final ValueChanged<OrbitStarter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final line = BorderSide(color: colors.lineHairline);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final starter in starters)
            DecoratedBox(
              decoration: BoxDecoration(border: Border(bottom: line)),
              child: Semantics(
                button: true,
                hint: 'Preenche a mensagem',
                child: InkWell(
                  onTap: () => onSelected(starter),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: OrbitSpace.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              starter.label,
                              style: OrbitType.body.copyWith(
                                color: colors.contentSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: OrbitSpace.md),
                          ExcludeSemantics(
                            child: Icon(
                              Icons.north_east,
                              size: OrbitSize.iconSm,
                              color: colors.contentTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
