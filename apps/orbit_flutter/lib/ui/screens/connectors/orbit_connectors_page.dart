import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../models/google_connector.dart';
import '../../components/orbit_list.dart';
import '../../components/orbit_mark.dart';
import '../../theme/orbit_theme.dart';

/// Conectores (Etapa 6b).
///
/// Antes: título duplicado, busca + 4 filtros + 2 seções para 8 itens e um
/// card com contorno por grupo. Agora: o título fica só na barra do app, a
/// busca é o único controle, os conectados sobem para o topo e cada grupo é
/// um bloco tonal ([OrbitListGroup]) com [OrbitListRow].
///
/// Os erros de conexão chegam por snackbar em linguagem simples (ver
/// `_connectGoogleService`); esta tela não mostra detalhes técnicos.
class OrbitConnectorsPage extends StatefulWidget {
  const OrbitConnectorsPage({
    super.key,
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
  State<OrbitConnectorsPage> createState() => _OrbitConnectorsPageState();
}

class _OrbitConnectorsPageState extends State<OrbitConnectorsPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(GoogleConnector connector) {
    if (_query.isEmpty) return true;
    final query = _query.toLowerCase();
    return connector.name.toLowerCase().contains(query) ||
        connector.description.toLowerCase().contains(query);
  }

  Widget _row(GoogleConnector connector) => _ConnectorRow(
        connector: connector,
        connected: widget.connectedServices.contains(connector.id),
        connecting: widget.connectingServiceId == connector.id,
        enabled: widget.connectingServiceId == null,
        onConnect: () => widget.onConnect(connector),
      );

  List<Widget> _section(String title, List<GoogleConnector> items) => [
        const SizedBox(height: OrbitSpace.xxl),
        OrbitSectionLabel(title),
        OrbitListGroup(
          dividerIndent: OrbitSpace.lg + 40 + OrbitSpace.md,
          children: [for (final item in items) _row(item)],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final visible = widget.connectors.where(_matches).toList();
    final connected = visible
        .where((item) => widget.connectedServices.contains(item.id))
        .toList();
    final available = visible
        .where((item) => !widget.connectedServices.contains(item.id))
        .toList();
    final communication =
        available.where((item) => item.isCommunication).toList();
    final content = available.where((item) => !item.isCommunication).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: OrbitSize.contentMax),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OrbitSpace.lg,
            OrbitSpace.sm,
            OrbitSpace.lg,
            OrbitSpace.xxxl,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.xs),
              child: Text(
                'Conecte só o que você quer consultar. O Orbit pede acesso '
                'somente leitura e não altera nada nas suas contas.',
                style: OrbitType.body.copyWith(color: colors.contentSecondary),
              ),
            ),
            if (widget.accountEmail != null) ...[
              const SizedBox(height: OrbitSpace.xxl),
              const OrbitSectionLabel('Conta'),
              OrbitListGroup(
                children: [
                  OrbitListRow(
                    title: 'Conta Google',
                    subtitle: widget.accountEmail,
                    semanticLabel: 'Conta Google: ${widget.accountEmail}',
                    stackTrailingOnLargeText: true,
                    leading: const _ServiceIcon(
                      icon: Icons.account_circle_outlined,
                    ),
                    trailing: TextButton(
                      onPressed: widget.connectingServiceId == null
                          ? widget.onDisconnect
                          : null,
                      child: const Text('Desconectar'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: OrbitSpace.xxl),
            TextField(
              key: const Key('connectors-search-field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              style: OrbitType.body.copyWith(color: colors.contentPrimary),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar serviço',
                prefixIcon: Icon(
                  Icons.search,
                  size: OrbitSize.iconSm,
                  color: colors.contentTertiary,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close, size: OrbitSize.iconSm),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            if (visible.isEmpty)
              OrbitEmptyState(
                title: 'Nenhum conector encontrado',
                message: 'Nada corresponde a “$_query”. '
                    'Tente o nome do serviço, como Gmail ou Drive.',
              )
            else ...[
              if (connected.isNotEmpty) ..._section('Conectados', connected),
              if (communication.isNotEmpty)
                ..._section('Comunicação e agenda', communication),
              if (content.isNotEmpty)
                ..._section('Arquivos e conteúdo', content),
            ],
            const SizedBox(height: OrbitSpace.xxl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.xs),
              child: Text(
                'Por enquanto, as respostas de demonstração do chat não usam '
                'os dados dos serviços conectados.',
                style: OrbitType.caption.copyWith(
                  color: colors.contentTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectorRow extends StatelessWidget {
  const _ConnectorRow({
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
    final colors = OrbitColors.of(context);
    final status = connecting
        ? 'Conectando'
        : connected
            ? 'Conectado'
            : 'Não conectado';

    final Widget trailing;
    if (connecting) {
      trailing = Semantics(
        liveRegion: true,
        label: 'Conectando ${connector.name}',
        child: const SizedBox.square(
          dimension: OrbitSize.touch,
          child: Center(child: OrbitActivity(size: 20)),
        ),
      );
    } else if (connected) {
      // Status, não botão: cor de sucesso (9,67:1) + ponto + texto; o estado
      // não depende só da cor e não se confunde com um "Conectar" desabilitado.
      trailing = ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: OrbitSpace.sm),
              Text(
                'Conectado',
                style: OrbitType.label.copyWith(color: colors.success),
              ),
            ],
          ),
        ),
      );
    } else {
      // Botão tonal neutro: 8 "Conectar" em âmbar diluíam o acento. Texto
      // 12,58:1; desabilitado continua pílula (4,62:1), então segue legível
      // como botão.
      trailing = TextButton(
        onPressed: enabled ? onConnect : null,
        style: TextButton.styleFrom(
          backgroundColor: colors.surfacePressed,
          foregroundColor: colors.contentPrimary,
          disabledBackgroundColor: colors.surfacePressed,
          disabledForegroundColor: colors.contentTertiary,
          minimumSize: const Size(64, 40),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.lg),
          shape: const StadiumBorder(),
        ),
        child: Text(
          'Conectar',
          semanticsLabel: 'Conectar ${connector.name}',
        ),
      );
    }

    return OrbitListRow(
      title: connector.name,
      subtitle: connector.description,
      semanticLabel: '${connector.name}. $status. ${connector.description}',
      stackTrailingOnLargeText: !connected,
      leading: _ServiceIcon(icon: connector.icon, asset: connector.iconAsset),
      trailing: trailing,
    );
  }
}

class _ServiceIcon extends StatelessWidget {
  const _ServiceIcon({required this.icon, this.asset});

  final IconData icon;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final Widget glyph;
    if (asset == null) {
      glyph = Icon(icon, size: 22, color: colors.contentPrimary);
    } else {
      // O ícone de Contatos já é um círculo cheio: fica um pouco menor.
      final size = asset!.contains('contacts') ? 22.0 : 24.0;
      glyph = SizedBox.square(
        dimension: size,
        child: SvgPicture.asset(asset!, fit: BoxFit.contain),
      );
    }
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.surfacePressed,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: glyph,
      ),
    );
  }
}
