import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/conversation.dart';

abstract interface class ConversationStore {
  Future<List<Conversation>> load();
  Future<void> save(List<Conversation> conversations);
}

class SharedPreferencesConversationStore implements ConversationStore {
  SharedPreferencesConversationStore({String? userId})
      : _storageKey =
            userId == null ? _baseStorageKey : '$_baseStorageKey.user.$userId';

  static const _baseStorageKey = 'orbit.conversation-history.v1';
  final String _storageKey;

  @override
  Future<List<Conversation>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException(
          'O histórico local não contém uma lista de conversas.');
    }
    return decoded.take(100).map(Conversation.fromJson).toList();
  }

  @override
  Future<void> save(List<Conversation> conversations) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(
          conversations.map((conversation) => conversation.toJson()).toList()),
    );
    if (!saved)
      throw StateError('O dispositivo recusou a gravação do histórico.');
  }
}
