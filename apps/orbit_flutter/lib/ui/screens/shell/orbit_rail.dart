import 'package:flutter/material.dart';

import '../../theme/orbit_theme.dart';
import '../../navigation/orbit_page.dart';

/// Largura do rail (M3: 80 dp).
const orbitRailWidth = 80.0;

/// Rail de navegação: tablet (600–839 dp) e desktop com a barra recolhida.
///
/// É a barra lateral recolhida, com os mesmos destinos: o botão de menu abre a
/// barra completa (com Recentes), "Nova conversa" é a ação principal, e
/// "Conectores"/"Arquivadas" são destinos com rótulo visível. Seleção por
/// pílula de tom mais claro (sem ✓, sem âmbar). A conta fica na base.
class OrbitRail extends StatelessWidget {
  const OrbitRail({
    super.key,
    required this.page,
    required this.menuTooltip,
    required this.onMenu,
    required this.onNewChat,
    required this.onSelectPage,
    required this.account,
  });

  final OrbitPage page;
  final String menuTooltip;
  final VoidCallback onMenu;
  final VoidCallback onNewChat;
  final ValueChanged<OrbitPage> onSelectPage;
  final Widget account;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return ColoredBox(
      color: colors.surfaceRaised,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: orbitRailWidth,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: OrbitSpace.sm),
                      IconButton(
                        tooltip: menuTooltip,
                        color: colors.contentSecondary,
                        onPressed: onMenu,
                        icon: const Icon(Icons.menu),
                      ),
                      const SizedBox(height: OrbitSpace.sm),
                      Tooltip(
                        message: 'Nova conversa',
                        child: Material(
                          color: colors.surfacePressed,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(OrbitRadius.md),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onNewChat,
                            splashFactory: NoSplash.splashFactory,
                            highlightColor: colors.lineHairline,
                            child: SizedBox.square(
                              dimension: 56,
                              child: Icon(
                                Icons.add,
                                color: colors.contentPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: OrbitSpace.xl),
                      _RailDestination(
                        icon: Icons.hub_outlined,
                        label: 'Conectores',
                        selected: page == OrbitPage.connectors,
                        onTap: () => onSelectPage(OrbitPage.connectors),
                      ),
                      const SizedBox(height: OrbitSpace.md),
                      _RailDestination(
                        icon: Icons.inventory_2_outlined,
                        label: 'Arquivadas',
                        selected: page == OrbitPage.archives,
                        onTap: () => onSelectPage(OrbitPage.archives),
                      ),
                      const Spacer(),
                      account,
                      const SizedBox(height: OrbitSpace.md),
                    ],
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

class _RailDestination extends StatelessWidget {
  const _RailDestination({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final foreground =
        selected ? colors.contentPrimary : colors.contentSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        borderRadius: BorderRadius.circular(OrbitRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56, minWidth: 72),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: OrbitMotion.of(context, OrbitMotion.fast),
                curve: OrbitMotion.standard,
                width: 56,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? colors.surfacePressed : Colors.transparent,
                  borderRadius: BorderRadius.circular(OrbitRadius.pill),
                ),
                child: Icon(icon, size: OrbitSize.iconSm, color: foreground),
              ),
              const SizedBox(height: OrbitSpace.xs),
              MediaQuery.withClampedTextScaling(
                // O rail tem 80 dp: o rótulo cresce até 1,3× e depois
                // quebra; o nome completo continua no Semantics.
                maxScaleFactor: 1.3,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: OrbitType.caption.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
