import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';
import 'package:orbit_flutter/ui/screens/auth/orbit_sign_in_screen.dart';

void main() {
  testWidgets('login Google explica que o primeiro acesso cria a conta', (tester) async {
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
    expect(find.byKey(const Key('continue-as-guest-button')), findsOneWidget);
  });

  testWidgets('durante o desenvolvimento é possível continuar como convidado',
      (tester) async {
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('continue-as-guest-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
    expect(find.byKey(const Key('account-menu')), findsOneWidget);
  });

  testWidgets('restaura a sessão Firebase e oferece sair da conta', (tester) async {
    const user = OrbitAuthUser(uid: 'firebase-uid', email: 'pessoa@example.com');
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(user: user),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta'), findsOneWidget);
  });

  testWidgets('login indisponível mostra aviso simples e o detalhe só em '
      'desenvolvimento', (tester) async {
    const reason = 'Firebase ainda não está configurado.';
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(signInUnavailableReason: reason),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.byKey(const Key('google-sign-in-button')),
    );
    expect(button.onPressed, isNull);
    expect(find.text(orbitSignInUnavailableMessage), findsOneWidget);
    // Testes rodam em modo debug: o motivo técnico aparece como detalhe de
    // desenvolvimento, separado da frase principal.
    expect(find.text('Para desenvolvimento'), findsOneWidget);
    expect(find.text(reason), findsOneWidget);
  });

  testWidgets('enquanto conecta, o botão mostra progresso e não aceita toque',
      (tester) async {
    final pending = Completer<OrbitAuthUser>();
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(signIn: () => pending.future),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('google-sign-in-button')));
    await tester.pump();

    expect(find.text('Conectando…'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('google-sign-in-button')),
    );
    expect(button.onPressed, isNull);

    pending.completeError(const OrbitAuthException('Falha de teste.'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Continuar com o Google'), findsOneWidget);
    expect(find.text('Falha de teste.'), findsOneWidget);
  });

  testWidgets('falha inesperada vira frase simples, sem texto técnico',
      (tester) async {
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(
          signIn: () async =>
              throw StateError('PlatformException(sign_in_failed, 10)'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('google-sign-in-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('PlatformException'), findsNothing);
    expect(find.textContaining('Verifique sua conexão'), findsOneWidget);
  });

  testWidgets('cancelar o login do Google não mostra erro', (tester) async {
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(
          signIn: () async => throw const GoogleSignInException(
            code: GoogleSignInExceptionCode.canceled,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('google-sign-in-button')));
    await tester.pumpAndSettle();

    expect(find.text('Continuar com o Google'), findsOneWidget);
    expect(find.textContaining('Não foi possível'), findsNothing);
  });
}

class _FakeAuthService implements OrbitAuthService {
  _FakeAuthService({this.signInUnavailableReason, this.user, this.signIn});

  @override
  final String? signInUnavailableReason;

  final OrbitAuthUser? user;
  final Future<OrbitAuthUser> Function()? signIn;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      Stream<OrbitAuthUser?>.value(user);

  @override
  GoogleSignInClient? get googleSignIn => null;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
    final signIn = this.signIn;
    if (signIn != null) return signIn();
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
