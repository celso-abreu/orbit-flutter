import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';

void main() {
  testWidgets('login Google explica que o primeiro acesso cria a conta',
      (tester) async {
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar no Orbit'), findsOneWidget);
    expect(find.textContaining('criada automaticamente'), findsOneWidget);
    expect(find.byKey(const Key('google-sign-in-button')), findsOneWidget);
    expect(find.text('Continuar sem conta'), findsOneWidget);
  });

  testWidgets('continua sem conta sem iniciar o login Google', (tester) async {
    final auth = _FakeAuthService();
    final guestStore = _MemoryConversationStore();
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: auth,
        storeForUser: (user) {
          expect(user, isNull);
          return guestStore;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('continue-as-guest-button')));
    await tester.pumpAndSettle();

    final workspace = tester.widget<OrbitShell>(find.byType(OrbitShell));
    expect(workspace.isGuest, isTrue);
    expect(workspace.store, same(guestStore));
    expect(auth.signInAttempts, 0);
    expect(find.text('O que devemos criar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Entrar com Google'), findsOneWidget);
  });

  testWidgets('restaura a sessão Firebase e oferece sair da conta',
      (tester) async {
    const user =
        OrbitAuthUser(uid: 'firebase-uid', email: 'pessoa@example.com');
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(user: user),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta'), findsOneWidget);
  });

  testWidgets('login indisponível ainda permite continuar sem conta',
      (tester) async {
    const message = 'Firebase ainda não está configurado.';
    final auth = _FakeAuthService(signInUnavailableReason: message);
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: auth,
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.byKey(const Key('google-sign-in-button')),
    );
    expect(button.onPressed, isNull);
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Continuar sem conta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('composer-input')), findsOneWidget);
    expect(auth.signInAttempts, 0);
  });
}

class _FakeAuthService implements OrbitAuthService {
  _FakeAuthService({this.signInUnavailableReason, this.user});

  @override
  final String? signInUnavailableReason;

  final OrbitAuthUser? user;
  int signInAttempts = 0;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      Stream<OrbitAuthUser?>.value(user);

  @override
  GoogleSignInClient? get googleSignIn => null;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
    signInAttempts++;
    throw const OrbitAuthException('Falha de teste.');
  }

  @override
  Future<void> signOut() async {}
}

class _MemoryConversationStore implements ConversationStore {
  List<Conversation> conversations = [];

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}
