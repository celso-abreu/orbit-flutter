import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('mantém o histórico de cada UID separado do histórico convidado',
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
    final userStore =
        SharedPreferencesConversationStore(userId: 'firebase-uid');
    await guestStore.save([guestConversation]);
    await userStore.save([userConversation]);

    expect((await guestStore.load()).single.id, 'guest-chat');
    expect((await userStore.load()).single.id, 'account-chat');
  });
}
