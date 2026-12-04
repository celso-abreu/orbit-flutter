import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/conversation.dart';

/// Persistência do histórico local de conversas.
abstract interface class ConversationStore {
  Future<List<Conversation>> load();
  Future<void> save(List<Conversation> conversations);
}

/// Histórico salvo em `SharedPreferences` como JSON.
///
/// Cada conta autenticada usa uma chave própria com o UID; convidados mantêm a
/// chave legada `orbit.conversation-history.v1`. O limite de 100 conversas
/// protege o carregamento da UI e o tamanho do armazenamento local.
class SharedPreferencesConversationStore implements ConversationStore {
  SharedPreferencesConversationStore({String? userId})
      : _storageKey = userId == null || userId.isEmpty
            ? _baseStorageKey
            : '$_baseStorageKey.user.$userId';

  static const _baseStorageKey = 'orbit.conversation-history.v1';
  static const maxConversations = 100;

  final String _storageKey;

  @override
  Future<List<Conversation>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return [];

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw const FormatException(
        'O histórico local não é um JSON válido.',
      );
    }
    if (decoded is! List) {
      throw const FormatException(
        'O histórico local não contém uma lista de conversas.',
      );
    }

    final conversations = <Conversation>[];
    for (final item in decoded.take(maxConversations)) {
      try {
        conversations.add(Conversation.fromJson(item));
      } on FormatException {
        // Um item corrompido não deve descartar o restante do histórico.
        continue;
      }
    }
    return conversations;
  }

  @override
  Future<void> save(List<Conversation> conversations) async {
    final preferences = await SharedPreferences.getInstance();
    final payload = conversations
        .take(maxConversations)
        .map((conversation) => conversation.toJson())
        .toList();
    final saved = await preferences.setString(_storageKey, jsonEncode(payload));
    if (!saved) {
      throw StateError('O dispositivo recusou a gravação do histórico.');
    }
  }
}
