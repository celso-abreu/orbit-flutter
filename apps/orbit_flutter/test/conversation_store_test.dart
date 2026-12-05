import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'mantém o histórico de cada UID separado do histórico convidado',
    () async {
      final now = DateTime.utc(2026, 11, 13);
      final guestConversation = Conversation(
        id: 'guest-chat',
        title: 'Histórico local',
        createdAt: now,
        updatedAt: now,
        turns: const [],
      );
      final userConversation = Conversation(
        id: 'account-chat',
        title: 'Histórico da conta',
        createdAt: now,
        updatedAt: now,
        turns: const [],
      );

      final guestStore = SharedPreferencesConversationStore();
      final userStore = SharedPreferencesConversationStore(
        userId: 'firebase-uid',
      );
      await guestStore.save([guestConversation]);
      await userStore.save([userConversation]);

      expect((await guestStore.load()).single.id, 'guest-chat');
      expect((await userStore.load()).single.id, 'account-chat');
    },
  );

  test('devolve uma lista vazia quando não há histórico salvo', () async {
    expect(await SharedPreferencesConversationStore().load(), isEmpty);
  });

  test('preserva as conversas válidas quando um item está corrompido', () async {
    final now = DateTime.utc(2026, 11, 13);
    SharedPreferences.setMockInitialValues({
      'orbit.conversation-history.v1':
          '[{"id":"ok","title":"Válida","createdAt":"${now.toIso8601String()}",'
          '"updatedAt":"${now.toIso8601String()}","turns":[]},'
          '{"id":"quebrada"}]',
    });

    final conversations = await SharedPreferencesConversationStore().load();

    expect(conversations.map((item) => item.id), ['ok']);
  });

  test(
    'ignora a parte do histórico acima do limite de 100 conversas',
    () async {
      final now = DateTime.utc(2026, 11, 13);
      final conversations = List.generate(
        105,
        (index) => Conversation(
          id: 'chat-$index',
          title: 'Conversa $index',
          createdAt: now,
          updatedAt: now,
          turns: const [],
        ),
      );

      final store = SharedPreferencesConversationStore();
      await store.save(conversations);

      final loaded = await store.load();
      expect(loaded, hasLength(100));
      expect(loaded.first.id, 'chat-0');
      expect(loaded.last.id, 'chat-99');
    },
  );

  test('preserva a estrela de favorita no histórico salvo', () async {
    final now = DateTime.utc(2026, 12, 2);
    final store = SharedPreferencesConversationStore();
    await store.save([
      Conversation(
        id: 'fav-chat',
        title: 'Conversa favorita',
        createdAt: now,
        updatedAt: now,
        turns: const [],
        isFavorite: true,
      ),
    ]);

    final loaded = (await store.load()).single;
    expect(loaded.isFavorite, isTrue);
    expect(loaded.copyWith(isFavorite: false).isFavorite, isFalse);
  });

  test('histórico antigo sem a estrela carrega como não favorita', () {
    final conversation = Conversation.fromJson({
      'id': 'old-chat',
      'title': 'Conversa antiga',
      'createdAt': '2026-12-01T00:00:00.000Z',
      'updatedAt': '2026-12-01T00:00:00.000Z',
      'turns': <Object?>[],
    });
    expect(conversation.isFavorite, isFalse);
  });
}
