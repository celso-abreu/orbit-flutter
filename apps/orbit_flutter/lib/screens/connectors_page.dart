import 'package:flutter/material.dart';

import '../models/google_connector.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../widgets/connector_action_button.dart';
import '../widgets/orbit_empty_state.dart';
import '../widgets/orbit_page_intro.dart';
import '../widgets/orbit_screen_scaffold.dart';
import '../widgets/orbit_service_icon.dart';
import '../widgets/orbit_surface_card.dart';

enum ConnectorFilter {
  all('Todos'),
  communication('Comunicação'),
  content('Arquivos e conteúdo'),
  connected('Conectados');

  const ConnectorFilter(this.label);
  final String label;
}

class ConnectorsPage extends StatefulWidget {
  const ConnectorsPage({
    required this.connectors,
    required this.connectedServices,
    required this.accountEmail,
    required this.connectingServiceId,
    required this.onConnect,
    required this.onDisconnect,
  });

  final List<GoogleConnector> connectors;
  final Set<String> connectedServices;
  final String? accountEmail;
  final String? connectingServiceId;
  final ValueChanged<GoogleConnector> onConnect;
  final VoidCallback onDisconnect;

  @override
  State<ConnectorsPage> createState() => ConnectorsPageState();
}

class ConnectorsPageState extends State<ConnectorsPage> {
  final TextEditingController _searchController = TextEditingController();
  ConnectorFilter _selectedFilter = ConnectorFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const communicationConnectorIds = {
      'gmail',
      'calendar',
      'contacts',
      'tasks'
    };
    final query = _searchQuery.toLowerCase();

    final matchingConnectors = widget.connectors.where((connector) {
      if (query.isNotEmpty) {
        final matchesName = connector.name.toLowerCase().contains(query);
        final matchesDesc = connector.description.toLowerCase().contains(query);
        if (!matchesName && !matchesDesc) return false;
      }
      switch (_selectedFilter) {
        case ConnectorFilter.all:
          return true;
        case ConnectorFilter.communication:
          return communicationConnectorIds.contains(connector.id);
        case ConnectorFilter.content:
          return !communicationConnectorIds.contains(connector.id);
        case ConnectorFilter.connected:
          return widget.connectedServices.contains(connector.id);
      }
    }).toList();

    final showSections =
        _selectedFilter == ConnectorFilter.all && query.isEmpty;
    final communicationConnectors = matchingConnectors
        .where((connector) => communicationConnectorIds.contains(connector.id))
        .toList();
    final contentConnectors = matchingConnectors
        .where((connector) => !communicationConnectorIds.contains(connector.id))
        .toList();

    return OrbitScreenScaffold(
      children: [
            const OrbitPageIntro(
              title: 'Serviços Google',
              description:
                  'Conecte apenas o que deseja consultar. Todas as permissões são somente leitura.',
            ),
            if (widget.accountEmail != null) ...[
              _ConnectedAccountCard(
                email: widget.accountEmail!,
                enabled: widget.connectingServiceId == null,
                onDisconnect: widget.onDisconnect,
              ),
              const SizedBox(height: 24),
            ],
            Container(
              decoration: BoxDecoration(
                color: OrbitAppleTokens.groupedSurface,
                borderRadius:
                    BorderRadius.circular(OrbitAppleTokens.controlRadius),
                border: Border.all(
                  color: OrbitAppleTokens.separatorFor(context),
                ),
              ),
              child: TextField(
                key: const Key('connectors-search-field'),
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: OrbitAppleTokens.body.copyWith(fontSize: 15),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'Buscar conectores ou serviços…',
                  hintStyle:
                      OrbitAppleTokens.secondaryBody.copyWith(fontSize: 15),
                  prefixIcon: const Icon(
                    OrbitIcons.search,
                    size: 20,
                    color: OrbitAppleTokens.secondaryLabel,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(
                            OrbitIcons.close,
                            size: 18,
                            color: OrbitAppleTokens.secondaryLabel,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final filter in ConnectorFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterChip(
                        label: filter.label,
                        filter: filter,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (showSections) ...[
              _ConnectorSection(
                title: 'Comunicação e agenda',
                connectors: communicationConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
              const SizedBox(height: 24),
              _ConnectorSection(
                title: 'Arquivos e conteúdo',
                connectors: contentConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
            ] else if (matchingConnectors.isNotEmpty) ...[
              _ConnectorSection(
                title: _selectedFilter == ConnectorFilter.communication
                    ? 'Comunicação e agenda'
                    : _selectedFilter == ConnectorFilter.content
                        ? 'Arquivos e conteúdo'
                        : _selectedFilter == ConnectorFilter.connected
                            ? 'Serviços conectados'
                            : 'Resultados (${matchingConnectors.length})',
                connectors: matchingConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: OrbitEmptyState(
                    icon: OrbitIcons.searchOff,
                    title: 'Nenhum conector encontrado',
                    titleStyle: OrbitAppleTokens.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    message: query.isNotEmpty
                        ? 'Nenhum resultado para "$_searchQuery".'
                        : 'Nenhum conector nesta categoria.',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OrbitAppleTokens.elevatedSurface,
                borderRadius:
                    BorderRadius.circular(OrbitAppleTokens.controlRadius),
                border: Border.all(
                  color: OrbitAppleTokens.separatorFor(context),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      OrbitIcons.lock,
                      size: 18,
                      color: OrbitAppleTokens.secondaryLabel,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'As conexões são apenas para consulta. Os dados ainda não são usados pelas respostas demonstrativas do chat.',
                      style: OrbitAppleTokens.footnote,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required ConnectorFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = filter);
      },
      showCheckmark: false,
      selectedColor: OrbitAppleTokens.primaryLabel,
      backgroundColor: OrbitAppleTokens.groupedSurface,
      labelStyle: TextStyle(
        color: isSelected
            ? OrbitAppleTokens.pageBackground
            : OrbitAppleTokens.secondaryLabel,
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected
              ? Colors.transparent
              : OrbitAppleTokens.separatorFor(context),
        ),
      ),
    );
  }
}

class _ConnectorSection extends StatelessWidget {
  const _ConnectorSection({
    required this.title,
    required this.connectors,
    required this.connectedServices,
    required this.connectingServiceId,
    required this.onConnect,
  });

  final String title;
  final List<GoogleConnector> connectors;
  final Set<String> connectedServices;
  final String? connectingServiceId;
  final ValueChanged<GoogleConnector> onConnect;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: OrbitAppleTokens.sectionHeader),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
            ),
            child: Column(
              children: [
                for (var index = 0; index < connectors.length; index++) ...[
                  _ConnectorServiceRow(
                    connector: connectors[index],
                    connected: connectedServices.contains(connectors[index].id),
                    connecting: connectingServiceId == connectors[index].id,
                    enabled: connectingServiceId == null,
                    onConnect: () => onConnect(connectors[index]),
                  ),
                  if (index < connectors.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 74,
                      endIndent: 16,
                      color: OrbitAppleTokens.separatorFor(context),
                    ),
                ],
              ],
            ),
          ),
        ],
      );
}

class _ConnectedAccountCard extends StatelessWidget {
  const _ConnectedAccountCard({
    required this.email,
    required this.enabled,
    required this.onDisconnect,
  });

  final String email;
  final bool enabled;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Conta Google conectada',
          style: OrbitAppleTokens.headline,
        ),
        const SizedBox(height: 2),
        Text(email, style: OrbitAppleTokens.subhead),
      ],
    );
    final action = TextButton(
      onPressed: enabled ? onDisconnect : null,
      child: const Text('Desconectar'),
    );

    return OrbitSurfaceCard(
      minHeight: OrbitAppleTokens.listRowMinHeight,
      child: OrbitAppleTokens.usesLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OrbitServiceIcon(icon: OrbitIcons.accountCircle),
                    const SizedBox(width: 14),
                    Expanded(child: details),
                  ],
                ),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: action),
              ],
            )
          : Row(
              children: [
                const OrbitServiceIcon(icon: OrbitIcons.accountCircle),
                const SizedBox(width: 14),
                Expanded(child: details),
                action,
              ],
            ),
    );
  }
}

class _ConnectorServiceRow extends StatelessWidget {
  const _ConnectorServiceRow({
    required this.connector,
    required this.connected,
    required this.connecting,
    required this.enabled,
    required this.onConnect,
  });

  final GoogleConnector connector;
  final bool connected;
  final bool connecting;
  final bool enabled;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final isLargeText = OrbitAppleTokens.usesLargeText(context);
    final status = connected ? 'Conectado' : 'Não conectado';
    final action = _ConnectorAction(
      connectorName: connector.name,
      connected: connected,
      connecting: connecting,
      enabled: enabled,
      onConnect: onConnect,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(connector.name, style: OrbitAppleTokens.headline),
        const SizedBox(height: 3),
        Text(
          connected
              ? '$status · ${connector.description}'
              : connector.description,
          style: OrbitAppleTokens.subhead,
        ),
      ],
    );

    return Semantics(
      container: true,
      label: '${connector.name}. $status. ${connector.description}',
      child: Container(
        constraints:
            const BoxConstraints(minHeight: OrbitAppleTokens.listRowMinHeight),
        padding: const EdgeInsets.all(16),
        child: isLargeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OrbitServiceIcon(
                        icon: connector.icon,
                        asset: connector.iconAsset,
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: details),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: action),
                ],
              )
            : Row(
                children: [
                  OrbitServiceIcon(
                      icon: connector.icon, asset: connector.iconAsset),
                  const SizedBox(width: 14),
                  Expanded(child: details),
                  const SizedBox(width: 12),
                  action,
                ],
              ),
      ),
    );
  }
}

class OrbitServiceIcon extends StatelessWidget {
  const OrbitServiceIcon({required this.icon, this.asset});

  final IconData icon;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    Widget iconContent;
    if (asset == null) {
      iconContent = Icon(icon, size: 22, color: OrbitAppleTokens.primaryLabel);
    } else {
      iconContent = SizedBox(
        width: 24,
        height: 24,
        child: asset!.endsWith('.svg')
            ? SvgPicture.asset(
                asset!,
                fit: BoxFit.contain,
              )
            : Image.asset(
                asset!,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
      );
    }

    return Container(
      width: OrbitAppleTokens.controlMinSize,
      height: OrbitAppleTokens.controlMinSize,
      decoration: const BoxDecoration(
        color: OrbitAppleTokens.controlSurface,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 24,
          height: 24,
          child: Center(child: iconContent),
        ),
      ),
    );
  }
}
