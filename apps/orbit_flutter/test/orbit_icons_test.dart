import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/orbit_icons.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

const _fontAssets = {
  'OrbitLuminousSymbols': 'assets/fonts/orbit_luminous_symbols.ttf',
  'OrbitGoogleSymbols': 'assets/fonts/orbit_google_symbols.ttf',
};

const _icons = [
  OrbitIcons.accountCircle,
  OrbitIcons.add,
  OrbitIcons.archive,
  OrbitIcons.arrowBack,
  OrbitIcons.arrowUpward,
  OrbitIcons.attachment,
  OrbitIcons.calendar,
  OrbitIcons.camera,
  OrbitIcons.chat,
  OrbitIcons.check,
  OrbitIcons.checkCircle,
  OrbitIcons.close,
  OrbitIcons.connectors,
  OrbitIcons.contacts,
  OrbitIcons.delete,
  OrbitIcons.document,
  OrbitIcons.error,
  OrbitIcons.files,
  OrbitIcons.folder,
  OrbitIcons.image,
  OrbitIcons.incognito,
  OrbitIcons.incognitoActive,
  OrbitIcons.lock,
  OrbitIcons.mail,
  OrbitIcons.menu,
  OrbitIcons.mic,
  OrbitIcons.more,
  OrbitIcons.newChat,
  OrbitIcons.person,
  OrbitIcons.search,
  OrbitIcons.searchOff,
  OrbitIcons.sidebar,
  OrbitIcons.spreadsheet,
  OrbitIcons.stop,
  OrbitIcons.unarchive,
  OrbitIcons.video,
];

void main() {
  // As famílias de ícones do pubspec só são registradas no ambiente de
  // produção; em testes widget o carregamento explícito evita .notdef e
  // garante as métricas reais das fontes nos layouts. O binding precisa
  // existir antes para o rootBundle do setUpAll funcionar.
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadOrbitIconFonts);

  testWidgets('registra e carrega as duas fontes TTF locais', (tester) async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;

    for (final entry in _fontAssets.entries) {
      final registered = manifest.cast<Map<String, dynamic>>().singleWhere(
            (font) => font['family'] == entry.key,
          );
      final fonts = registered['fonts'] as List<dynamic>;
      expect(fonts.single['asset'], entry.value);
      final data = await rootBundle.load(entry.value);
      expect(data.getUint32(0), 0x00010000, reason: entry.value);
      expect(data.lengthInBytes, lessThan(64 * 1024));
      for (final icon in _icons.where((icon) => icon.fontFamily == entry.key)) {
        expect(
          _glyphIndex(data, icon.codePoint),
          greaterThan(0),
          reason: '${entry.key}: U+${icon.codePoint.toRadixString(16)} ausente',
        );
      }
      expect(_glyphIndex(data, 0x2603), 0);
      await (FontLoader(entry.key)..addFont(Future.value(data))).load();
    }

    for (final icon in _icons) {
      expect(_fontAssets, contains(icon.fontFamily));
      expect(icon.fontPackage, isNull);
    }
    expect(OrbitIcons.arrowBack.matchTextDirection, isTrue);
    expect(OrbitIcons.sidebar.codePoint, greaterThan(0xffff));
    expect(OrbitIcons.sidebar.matchTextDirection, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final icon in _icons)
                SizedBox.square(dimension: 44, child: Icon(icon)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Icon), findsNWidgets(_icons.length));
    // O motor entrega a notificação de mudança de fontes de forma
    // assíncrona; consome a notificação para não deixar um callback
    // transitivo pendente quando a árvore for descartada.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('composer e modo anônimo usam os novos ícones', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byIcon(OrbitIcons.add), findsOneWidget);
    // Microfone stub removido do composer (volta quando a voz existir).
    expect(find.byIcon(OrbitIcons.mic), findsNothing);
    expect(find.byIcon(OrbitIcons.arrowUpward), findsOneWidget);
    expect(find.byIcon(OrbitIcons.incognito), findsOneWidget);
    expect(find.byIcon(Icons.blur_circular), findsWidgets);
    expect(find.byTooltip('Entrada por voz em breve'), findsNothing);

    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();
    expect(find.byIcon(OrbitIcons.incognitoActive), findsOneWidget);
    expect(find.byTooltip('Desativar chat anônimo'), findsOneWidget);

    // O snackbar do modo anônimo dura 2 s e cobre o composer; pumpAndSettle
    // não espera timers, então avança o tempo para descartá-lo antes do
    // próximo toque.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar conteúdo'));
    await tester.pumpAndSettle();
    expect(find.byIcon(OrbitIcons.camera), findsOneWidget);
    expect(find.byIcon(OrbitIcons.image), findsOneWidget);
    expect(find.byIcon(OrbitIcons.files), findsOneWidget);
    expect(find.text('Conectores'), findsOneWidget);
    // Câmera e galeria agora capturam/selecionam de verdade: sem "Em breve".
    expect(find.text('Em breve'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop mantém navegação e marca com as novas fontes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byIcon(OrbitIcons.sidebar), findsOneWidget);
    // O botão de novo chat saiu da sidebar: 'Início' é a única entrada.
    expect(find.byIcon(OrbitIcons.newChat), findsNothing);
    // Atalhos horizontais (Lucide) + navegação vertical (Lucide).
    expect(find.byIcon(LucideIcons.search), findsOneWidget);
    expect(find.byIcon(LucideIcons.archive), findsOneWidget);
    expect(find.byIcon(LucideIcons.star), findsOneWidget);
    expect(find.byIcon(LucideIcons.messageSquare), findsOneWidget);
    expect(find.byIcon(LucideIcons.cpu), findsOneWidget);
    expect(find.byIcon(LucideIcons.workflow), findsOneWidget);
    expect(find.byIcon(LucideIcons.zap), findsOneWidget);
    expect(find.byIcon(Icons.blur_circular), findsWidgets);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conectores mantêm os logos SVG e a busca funciona',
      (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsWidgets);
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.byIcon(OrbitIcons.arrowBack), findsOneWidget);

    // O aviso de privacidade fica no fim da lista e a ListView constrói os
    // cartões sob demanda: rola até o ícone de cadeado ser construído.
    for (var passo = 0;
        passo < 12 && find.byIcon(OrbitIcons.lock).evaluate().isEmpty;
        passo++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -450));
      await tester.pumpAndSettle();
    }
    expect(find.byIcon(OrbitIcons.lock), findsOneWidget);

    // Volta ao topo para a busca ser reconstruída.
    for (var passo = 0;
        passo < 12 &&
            find.byKey(const Key('connectors-search-field')).evaluate().isEmpty;
        passo++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, 450));
      await tester.pumpAndSettle();
    }

    await tester.enterText(
      find.byKey(const Key('connectors-search-field')),
      'não existe este conector',
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(OrbitIcons.searchOff), findsOneWidget);
    expect(find.text('Nenhum conector encontrado'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Gmail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('arquivadas combina as duas fontes e preserva a restauração',
      (tester) async {
    final date = DateTime.utc(2026, 11, 16);
    final store = _MemoryConversationStore([
      Conversation(
        id: 'archived-1',
        title: 'Conversa arquivada',
        createdAt: date,
        updatedAt: date,
        turns: const [],
        isArchived: true,
      ),
    ]);
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    // 'Arquivados' agora é um atalho horizontal só de ícone (tooltip).
    await tester.tap(find.byTooltip('Arquivados'));
    await tester.pumpAndSettle();

    expect(find.byIcon(OrbitIcons.archive), findsOneWidget);
    expect(find.byIcon(OrbitIcons.unarchive), findsOneWidget);
    expect(find.byIcon(OrbitIcons.delete), findsOneWidget);
    await tester.tap(find.byTooltip('Restaurar conversa'));
    await tester.pumpAndSettle();
    expect(store.conversations.single.isArchived, isFalse);
    expect(tester.takeException(), isNull);
  });
}

// Lê as tabelas Unicode TrueType sem dependências extras. Carregar uma fonte
// não basta: um codepoint ausente pode renderizar .notdef sem lançar exceção.
int _glyphIndex(ByteData font, int codePoint) {
  var cmap = 0;
  for (var index = 0; index < font.getUint16(4); index++) {
    final record = 12 + index * 16;
    if (font.getUint32(record) == 0x636d6170) {
      cmap = font.getUint32(record + 8);
      break;
    }
  }
  if (cmap == 0) throw StateError('Fonte sem tabela cmap');

  for (var index = 0; index < font.getUint16(cmap + 2); index++) {
    final record = cmap + 4 + index * 8;
    final platform = font.getUint16(record);
    if (platform != 0 && platform != 3) continue;
    final table = cmap + font.getUint32(record + 4);
    final format = font.getUint16(table);
    if (format == 12) {
      final groups = font.getUint32(table + 12);
      for (var group = 0; group < groups; group++) {
        final offset = table + 16 + group * 12;
        final start = font.getUint32(offset);
        final end = font.getUint32(offset + 4);
        if (codePoint >= start && codePoint <= end) {
          return font.getUint32(offset + 8) + codePoint - start;
        }
      }
    } else if (format == 4 && codePoint <= 0xffff) {
      final segments = font.getUint16(table + 6) ~/ 2;
      final endCodes = table + 14;
      final startCodes = endCodes + segments * 2 + 2;
      final deltas = startCodes + segments * 2;
      final rangeOffsets = deltas + segments * 2;
      for (var segment = 0; segment < segments; segment++) {
        final start = font.getUint16(startCodes + segment * 2);
        final end = font.getUint16(endCodes + segment * 2);
        if (codePoint < start || codePoint > end) continue;
        final delta = font.getInt16(deltas + segment * 2);
        final rangePosition = rangeOffsets + segment * 2;
        final range = font.getUint16(rangePosition);
        if (range == 0) return (codePoint + delta) & 0xffff;
        final glyph = font.getUint16(
          rangePosition + range + (codePoint - start) * 2,
        );
        return glyph == 0 ? 0 : (glyph + delta) & 0xffff;
      }
    }
  }
  return 0;
}

class _MemoryConversationStore implements ConversationStore {
  _MemoryConversationStore([this.conversations = const []]);

  List<Conversation> conversations;

  @override
  Future<List<Conversation>> load() async => List.of(conversations);

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}
