import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';

class OrbitSidebarNavButton extends StatelessWidget {
  const OrbitSidebarNavButton({
    super.key,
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
    final background = selected
        ? OrbitAppleTokens.sidebarSelected
        : Colors.transparent;
    final foreground = selected
        ? OrbitAppleTokens.primaryLabel
        : OrbitAppleTokens.secondaryLabel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Semantics(
        selected: selected,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: OrbitAppleTokens.sidebarRowMinHeight,
          ),
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                OrbitAppleTokens.controlRadius,
              ),
              side: selected
                  ? const BorderSide(
                      color: OrbitAppleTokens.sidebarSelectedBorder,
                    )
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              highlightColor: OrbitAppleTokens.sidebarSurfacePressed,
              hoverColor: OrbitAppleTokens.sidebarSurface,
              focusColor: OrbitAppleTokens.sidebarSurfacePressed,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(icon, size: 22, color: foreground),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        style: OrbitAppleTokens.sidebarRow.copyWith(
                          color: foreground,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (selected)
                      const ExcludeSemantics(
                        child: Icon(
                          OrbitIcons.check,
                          size: 18,
                          color: OrbitAppleTokens.accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
