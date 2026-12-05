import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/app.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';

void main() {
  testWidgets('o app abre direto no workspace sem tela de login', (
    tester,
  ) async {
    await tester.pumpWidget(
      OrbitApp(
        store: _MemoryConversationStore(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.text('Entrar no Orbit'), findsNothing);
    expect(find.textContaining('criada automaticamente'), findsNothing);
    expect(find.byKey(const Key('google-sign-in-button')), findsNothing);
    expect(find.byKey(const Key('continue-as-guest-button')), findsNothing);
    expect(find.byKey(const Key('account-menu')), findsNothing);
  });

  testWidgets('sem serviço de autenticação o workspace também abre direto', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
  });
}

class _FakeAuthService implements OrbitAuthService {
  @override
  final String? signInUnavailableReason = null;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      Stream<OrbitAuthUser?>.value(null);

  @override
  GoogleSignInClient? get googleSignIn => null;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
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
