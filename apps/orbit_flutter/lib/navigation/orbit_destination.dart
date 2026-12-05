/// Páginas principais do workspace.
///
/// A navegação é feita por estado (sem rotas nomeadas) e cada destino
/// corresponde a uma tela do shell.
enum OrbitDestination {
  home('Orbit'),
  models('Modelos de IA'),
  connectors('Conectores'),
  archives('Arquivadas');

  const OrbitDestination(this.title);

  /// Título exibido no cabeçalho e na barra de aplicativo.
  final String title;
}

/// Captura do estado de navegação usada pelo histórico próprio do shell.
class NavigationSnapshot {
  const NavigationSnapshot({
    required this.destination,
    required this.selectedConversationId,
  });

  final OrbitDestination destination;
  final String? selectedConversationId;

  bool matches(NavigationSnapshot other) =>
      destination == other.destination &&
      selectedConversationId == other.selectedConversationId;
}
