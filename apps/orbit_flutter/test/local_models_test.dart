import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/falcon_model.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/local_models_controller.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';
import 'package:orbit_local_models/orbit_local_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sem conta, lista os modelos e só baixa após tocar no botão',
      (tester) async {
    final engine = _FakeLocalModels();
    final models = LocalModelsController(engine);
    await models.initialize();
    addTearDown(models.dispose);
    await tester.pumpWidget(
      OrbitApp(
        store: _Store(),
        localModels: models,
        authService: UnavailableOrbitAuthService(
          googleSignIn: GoogleSignInClient(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar sem conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos locais'));
    await tester.pumpAndSettle();

    expect(engine.installs, isEmpty);
    final scrollable = find.descendant(
      of: find.byKey(const Key('local-models-page')),
      matching: find.byType(Scrollable),
    );
    expect(find.text('Recomendado'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Baixar 7B'), 150,
        scrollable: scrollable);
    expect(find.text('Download: 3,28 GB'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Baixar 10B'), 150,
        scrollable: scrollable);
    expect(find.text('Experimental'), findsOneWidget);
    expect(find.text('Download: 3,99 GB'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Baixar 3B'), -150,
        scrollable: scrollable);
    await tester.pumpAndSettle();
    expect(find.text('Download: 2,22 GB'), findsOneWidget);
    expect(engine.installs, isEmpty);

    await tester.tap(find.text('Baixar 3B'));
    await tester.pump();
    expect(engine.installs, [FalconModel.threeB.downloadUri]);
    engine.progress!(LocalModelStage.download, 37);
    await tester.pump();
    expect(find.text('Baixando · 37%'), findsOneWidget);
    engine.downloads['3b'] = const LocalModelPartial(
      bytes: 822000000,
      incompatible: false,
    );
    await tester.ensureVisible(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(engine.cancelCount, 1);
    expect(models.isInstalled(FalconModel.threeB), isFalse);
    expect(find.text('822,00 MB de 2,22 GB salvos'), findsOneWidget);

    final resume = find.text('Retomar download');
    await tester.ensureVisible(resume);
    await tester.pumpAndSettle();
    await tester.tap(resume);
    await tester.pump();
    engine.progress!(LocalModelStage.prepare, 80);
    await tester.pump();
    expect(find.text('Preparando · 80%'), findsOneWidget);
    engine.completeInstall();
    await tester.pumpAndSettle();
    expect(models.activeModel, FalconModel.threeB);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Falcon3 3B · no dispositivo'), findsOneWidget);
  });

  testWidgets('informa quando o dispositivo não suporta a execução local',
      (tester) async {
    final engine = _FakeLocalModels(supported: false);
    final models = LocalModelsController(engine);
    await models.initialize();
    addTearDown(models.dispose);
    await tester.pumpWidget(OrbitApp(store: _Store(), localModels: models));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos locais'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Android ARM64'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Baixar 3B'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('reabre com download completo e permite retomar só o preparo',
      (tester) async {
    SharedPreferences.setMockInitialValues({'orbit.local-model.v1': '7b'});
    final engine = _FakeLocalModels(ids: ['7b']);
    engine.downloads['3b'] = LocalModelPartial(
      bytes: FalconModel.threeB.downloadBytes,
      incompatible: false,
    );
    final models = LocalModelsController(engine);
    await models.initialize();
    addTearDown(models.dispose);
    await _showModels(tester, models);

    expect(engine.installs, isEmpty);
    expect(models.activeModel, FalconModel.sevenB);
    expect(models.isInstalled(FalconModel.threeB), isFalse);
    expect(find.text('Download completo. O preparo pode continuar offline.'),
        findsOneWidget);
    final resume = find.text('Retomar preparo');
    await tester.ensureVisible(resume);
    await tester.tap(resume);
    await tester.pump();
    expect(find.text('Verificando · 0%'), findsOneWidget);
    expect(engine.installs, [FalconModel.threeB.downloadUri]);
    expect(models.isInstalled(FalconModel.threeB), isFalse);

    engine.progress!(LocalModelStage.prepare, 80);
    await tester.pump();
    expect(find.text('Preparando · 80%'), findsOneWidget);
    engine.completeInstall();
    await tester.pumpAndSettle();
    expect(models.isInstalled(FalconModel.threeB), isTrue);
    expect(models.partialFor(FalconModel.threeB), isNull);
    expect(models.activeModel, FalconModel.sevenB);
  });

  testWidgets('mantém o parcial recusado até confirmar o descarte',
      (tester) async {
    final engine = _FakeLocalModels(ids: ['7b']);
    engine.downloads['3b'] = const LocalModelPartial(
      bytes: 1310000000,
      incompatible: false,
    );
    final models = LocalModelsController(engine);
    await models.initialize();
    addTearDown(models.dispose);
    await _showModels(tester, models);

    const saved = '1,31 GB de 2,22 GB salvos';
    expect(engine.installs, isEmpty);
    expect(find.text(saved), findsOneWidget);
    final resume = find.text('Retomar download');
    await tester.ensureVisible(resume);
    await tester.tap(resume);
    await tester.pump();
    engine.operation!
        .completeError(PlatformException(code: 'resume_unavailable'));
    await tester.pumpAndSettle();
    // The page-level error can be outside the viewport after scrolling to the card.
    expect(models.error, contains('O download salvo foi mantido.'));
    expect(find.text(saved), findsOneWidget);
    expect(models.isInstalled(FalconModel.threeB), isFalse);

    final discard = find.text('Descartar download');
    await tester.ensureVisible(discard);
    await tester.tap(discard);
    await tester.pumpAndSettle();
    expect(find.text('Descartar download de Falcon3 3B?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(engine.downloads['3b']?.bytes, 1310000000);

    await tester.ensureVisible(discard);
    await tester.tap(discard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(engine.downloads, isEmpty);
    expect(engine.ids, ['7b']);
    expect(models.partialFor(FalconModel.threeB), isNull);
    final download = find.text('Baixar 3B');
    await tester.scrollUntilVisible(
      download,
      -150,
      scrollable: find.descendant(
        of: find.byKey(const Key('local-models-page')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(download, findsOneWidget);
    expect(engine.installs, hasLength(1));
  });

  test('restaura a seleção apenas se o arquivo ainda está instalado', () async {
    final engine = _FakeLocalModels(ids: ['3b', '7b', '10b']);
    final models = LocalModelsController(engine);
    addTearDown(models.dispose);
    await models.initialize();
    expect(models.activeModel, isNull);
    await models.select(FalconModel.tenB);

    final restored = LocalModelsController(engine);
    addTearDown(restored.dispose);
    await restored.initialize();
    expect(restored.activeModel, FalconModel.tenB);
    await restored.remove(FalconModel.tenB);
    expect(restored.activeModel, isNull);
    expect(engine.ids, ['3b', '7b']);
    expect(restored.isInstalled(FalconModel.sevenB), isTrue);

    // A setting restored from backup cannot activate missing weights.
    SharedPreferences.setMockInitialValues({'orbit.local-model.v1': '10b'});
    final missing = LocalModelsController(engine);
    addTearDown(missing.dispose);
    await missing.initialize();
    expect(missing.activeModel, isNull);
  });

  testWidgets('envia ao modelo ativo, junta UTF-8 e para o motor nativo',
      (tester) async {
    final engine = _FakeLocalModels(ids: ['7b']);
    final models = LocalModelsController(engine);
    await models.initialize();
    await models.select(FalconModel.sevenB);
    addTearDown(models.dispose);
    final store = _Store();
    await tester.pumpWidget(OrbitApp(store: store, localModels: models));
    await tester.pumpAndSettle();
    await _send(tester, 'Olá, Orbit');

    expect(engine.model, '7b');
    expect(engine.prompt, 'Olá, Orbit');
    expect(engine.history, isEmpty);
    expect(find.byTooltip('Parar resposta'), findsOneWidget);
    final answer = utf8.encode('Olá!');
    engine.token!(Uint8List.fromList(answer.sublist(0, 3)));
    engine.token!(Uint8List.fromList(answer.sublist(3)));
    await tester.pump();
    expect(find.text('Olá!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pumpAndSettle();
    expect(engine.cancelCount, 1);
    expect(models.busy, isFalse);
    final turn = store.conversations.single.turns.single;
    expect(turn.response, 'Olá!');
    expect(turn.localModelId, '7b');
    expect(find.textContaining('resposta progressiva de demonstração'),
        findsNothing);

    await _send(tester, 'Continue');
    expect(engine.history, ['Olá, Orbit', 'Olá!']);
    engine.token!(Uint8List.fromList(utf8.encode('Certo.')));
    engine.operation!.complete();
    await tester.pumpAndSettle();
    expect(store.conversations.single.turns.last.response, 'Certo.');
  });

  testWidgets('mantém conversa anônima local fora do histórico',
      (tester) async {
    final engine = _FakeLocalModels(ids: ['3b']);
    final models = LocalModelsController(engine);
    await models.initialize();
    await models.select(FalconModel.threeB);
    addTearDown(models.dispose);
    final store = _Store();
    await tester.pumpWidget(OrbitApp(store: store, localModels: models));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await _send(tester, 'Mensagem privada');
    engine.token!(Uint8List.fromList(utf8.encode('Resposta local.')));
    engine.operation!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Resposta local.'), findsOneWidget);
    expect(models.busy, isFalse);
    expect(store.conversations, isEmpty);
  });

  test('preserva a mensagem mesmo se a resposta local for interrompida', () {
    final turn = ChatTurn(
      id: 'turno',
      prompt: 'Olá',
      response: '',
      createdAt: DateTime.utc(2026, 11, 18),
      localModelId: '3b',
    );
    final restored = ChatTurn.fromJson(turn.toJson());
    expect(restored.response, isEmpty);
    expect(restored.localModelId, '3b');
    expect(restored.copyWith(response: 'Olá!').localModelId, '3b');
  });
}

Future<void> _showModels(
    WidgetTester tester, LocalModelsController models) async {
  await tester.pumpWidget(OrbitApp(store: _Store(), localModels: models));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Abrir navegação'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Modelos locais'));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('composer-input')), text);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('send-button')));
  await tester.pump();
}

class _Store implements ConversationStore {
  List<Conversation> conversations = [];

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}

class _FakeLocalModels implements LocalModelsPlatform {
  _FakeLocalModels({this.supported = true, List<String> ids = const []})
      : ids = List.of(ids);

  final bool supported;
  final List<String> ids;
  final List<Uri> installs = [];
  final Map<String, LocalModelPartial> downloads = {};
  Completer<void>? operation;
  void Function(LocalModelStage, int)? progress;
  void Function(Uint8List)? token;
  int cancelCount = 0;
  String? model;
  String? prompt;
  List<String>? history;

  @override
  Future<LocalModelsStatus?> status(List<LocalModelSource> sources) async {
    expect(sources.map((source) => source.id),
        FalconModel.values.map((model) => model.id));
    return supported
        ? LocalModelsStatus(
            installed: ids.toSet(), downloads: Map.of(downloads))
        : null;
  }

  @override
  Future<void> install(
    LocalModelSource source, {
    required void Function(LocalModelStage, int) onProgress,
  }) async {
    final entry =
        FalconModel.values.singleWhere((entry) => entry.id == source.id);
    expect(source.sha256, entry.sha256);
    expect(source.bytes, entry.downloadBytes);
    model = source.id;
    installs.add(source.url);
    progress = onProgress;
    operation = Completer<void>();
    await operation!.future;
  }

  void completeInstall() {
    ids.add(model!);
    downloads.remove(model);
    operation!.complete();
  }

  @override
  Future<void> discardDownload(String model) async {
    downloads.remove(model);
  }

  @override
  Future<void> remove(String model) async {
    ids.remove(model);
  }

  @override
  Future<void> generate({
    required String model,
    required String prompt,
    required List<String> history,
    required void Function(Uint8List) onToken,
  }) async {
    this.model = model;
    this.prompt = prompt;
    this.history = history;
    token = onToken;
    operation = Completer<void>();
    await operation!.future;
  }

  @override
  Future<void> cancel() async {
    cancelCount++;
    if (operation?.isCompleted == false) {
      token?.call(Uint8List.fromList(utf8.encode('não exibir após parar')));
      operation!.completeError(PlatformException(code: 'cancelled'));
    }
  }
}
