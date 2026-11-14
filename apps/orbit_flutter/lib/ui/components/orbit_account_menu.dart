import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';

enum _AccountAction { signIn, signOut }

/// Menu da conta. Fica em **um** lugar só: no rodapé da barra lateral
/// (variante linha) ou na base do rail (variante compacta).
class OrbitAccountMenu extends StatelessWidget {
  const OrbitAccountMenu({
    super.key = const Key('account-menu'),
    required this.label,
    required this.signedIn,
    required this.onSignIn,
    required this.onSignOut,
    this.compact = false,
  });

  /// E-mail, nome ou "Convidado".
  final String label;
  final bool signedIn;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  /// Só o avatar (rail).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final avatar = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: colors.surfacePressed,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        signedIn ? Icons.account_circle_outlined : Icons.person_outline,
        size: OrbitSize.iconSm,
        color: colors.contentPrimary,
      ),
    );

    return PopupMenuButton<_AccountAction>(
      tooltip: 'Conta: $label',
      position: PopupMenuPosition.over,
      onSelected: (action) {
        switch (action) {
          case _AccountAction.signIn:
            onSignIn();
          case _AccountAction.signOut:
            onSignOut();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<_AccountAction>(
          enabled: false,
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const PopupMenuDivider(),
        if (signedIn)
          const PopupMenuItem(
            value: _AccountAction.signOut,
            child: Text('Sair da conta'),
          )
        else
          const PopupMenuItem(
            value: _AccountAction.signIn,
            child: Text('Entrar com Google'),
          ),
      ],
      child: compact
          ? SizedBox.square(
              dimension: OrbitSize.touch,
              child: Center(child: avatar),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrbitSpace.lg,
                  vertical: OrbitSpace.sm,
                ),
                child: Row(
                  children: [
                    avatar,
                    const SizedBox(width: OrbitSpace.md),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrbitType.label.copyWith(
                          color: colors.contentPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.unfold_more,
                      size: OrbitSize.iconSm,
                      color: colors.contentTertiary,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
