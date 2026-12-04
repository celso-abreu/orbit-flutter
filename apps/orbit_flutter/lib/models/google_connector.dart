import '../orbit_icons.dart';

/// Conector Google exibido na tela de conectores.
///
/// Cada serviço pede apenas escopos de leitura, um de cada vez.
class GoogleConnector {
  const GoogleConnector({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.scopes,
    this.iconAsset,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;

  /// Asset local (SVG ou PNG) com a marca oficial do serviço.
  final String? iconAsset;

  /// Escopos OAuth somente leitura usados ao conectar o serviço.
  final List<String> scopes;
}

import 'package:flutter/widgets.dart';
