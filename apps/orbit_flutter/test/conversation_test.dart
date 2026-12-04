import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';

void main() {
  final now = DateTime.utc(2026, 11, 13, 10, 30);

  test('serializa e restaura uma conversa com turnos e anexos', () {
    final conversation = Conversation(
      id: 'chat-1',
      title: 'Planejamento',
      createdAt: now,
      updatedAt: now,
      isArchived: true,
      turns: [
        ChatTurn(
          id: 'turn-1',
          prompt: 'Resuma o projeto',
          response: 'Resumo',
          createdAt: now,
          attachments: const ['escopo.pdf'],
        ),
      ],
    );

    final restored = Conversation.fromJson(conversation.toJson());

    expect(restored.id, 'chat-1');
    expect(restored.title, 'Planejamento');
    expect(restored.isArchived, isTrue);
    expect(restored.turns.single.prompt, 'Resuma o projeto');
    expect(restored.turns.single.attachments, ['escopo.pdf']);
  });

  test('rejeita um turno sem os campos obrigatórios', () {
    expect(
      () => Conversation.fromJson({
        'id': 'chat-2',
        'title': 'Sem turnos válidos',
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'turns': [
          {'id': 'turn-2'},
        ],
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('gera título a partir do prompt e sinaliza anexos sem texto', () {
    expect(
      Conversation.titleFor('  Planejamento   semanal  ', 0),
      'Planejamento semanal',
    );
    expect(Conversation.titleFor('', 2), '2 arquivo(s) anexado(s)');
    expect(
      Conversation.titleFor('a' * 60, 0),
      '${'a' * 42}…',
    );
  });
}
