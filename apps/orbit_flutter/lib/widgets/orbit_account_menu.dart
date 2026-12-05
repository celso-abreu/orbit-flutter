import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../services/orbit_auth_service.dart';

enum AccountMenuAction { signIn, signOut }

class OrbitAccountMenu extends StatelessWidget {
  const OrbitAccountMenu({
    super.key,
    required this.user,
    required this.isGuest,
    required this.onSignIn,
    required this.onSignOut,
  });

  final OrbitAuthUser? user;
  final bool isGuest;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final accountLabel =
        user?.email ??
        user?.displayName ??
        (isGuest ? 'Convidado' : 'Conta Orbit');
    return PopupMenuButton<AccountMenuAction>(
      key: const Key('account-menu'),
      tooltip: 'Conta: $accountLabel',
      padding: EdgeInsets.zero,
      onSelected: (action) {
        switch (action) {
          case AccountMenuAction.signIn:
            onSignIn();
            break;
          case AccountMenuAction.signOut:
            onSignOut();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<AccountMenuAction>(
          enabled: false,
          child: Text(
            accountLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const PopupMenuDivider(),
        if (user == null)
          const PopupMenuItem(
            value: AccountMenuAction.signIn,
            child: Text('Entrar com Google'),
          )
        else
          const PopupMenuItem(
            value: AccountMenuAction.signOut,
            child: Text('Sair da conta'),
          ),
      ],
      child: CircleAvatar(
        radius: 18,
        backgroundColor: OrbitAppleTokens.sidebarSurface,
        child: ExcludeSemantics(
          child: Icon(
            user == null ? OrbitIcons.person : OrbitIcons.accountCircle,
            size: 21,
            color: OrbitAppleTokens.primaryLabel,
          ),
        ),
      ),
    );
  }
}
