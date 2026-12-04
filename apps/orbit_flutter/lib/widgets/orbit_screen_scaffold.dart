import 'package:flutter/material.dart';

import '../orbit_apple_tokens.dart';

/// Moldura comum das páginas secundárias (conectores e arquivadas).
///
/// Centraliza a largura máxima, o padding e a rolagem para que as páginas
/// cuidem apenas do conteúdo.
class OrbitScreenScaffold extends StatelessWidget {
  const OrbitScreenScaffold({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
            children: children,
          ),
        ),
      );
}
