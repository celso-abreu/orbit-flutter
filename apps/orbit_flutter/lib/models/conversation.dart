class ChatTurn {
  const ChatTurn({
    required this.id,
    required this.prompt,
    required this.response,
    required this.createdAt,
    this.attachments = const [],
    this.failed = false,
  });

  final String id;
  final String prompt;
  final String response;
  final DateTime createdAt;
  final List<String> attachments;

  /// A resposta deste turno falhou (inferência local ou rede) e pode ser
  /// gerada novamente com o botão "Tentar novamente".
  final bool failed;

  ChatTurn copyWith({String? response, bool? failed}) => ChatTurn(
        id: id,
        prompt: prompt,
        response: response ?? this.response,
        createdAt: createdAt,
        attachments: attachments,
        failed: failed ?? this.failed,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'prompt': prompt,
        'response': response,
        'createdAt': createdAt.toIso8601String(),
        'attachments': attachments,
        'failed': failed,
      };

  factory ChatTurn.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('Turno inválido no histórico.');
    }
    final data = Map<String, Object?>.from(json);
    final attachments = data['attachments'];
    return ChatTurn(
      id: _requiredString(data, 'id'),
      prompt: _requiredString(data, 'prompt'),
      response: _requiredString(data, 'response'),
      createdAt: DateTime.parse(_requiredString(data, 'createdAt')),
      attachments: attachments is List
          ? attachments.map((value) => value.toString()).toList()
          : const [],
      failed: data['failed'] == true,
    );
  }
}

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.turns,
    this.isArchived = false,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatTurn> turns;
  final bool isArchived;

  /// A conversa foi marcada com estrela e aparece na tela Favoritos.
  final bool isFavorite;

  Conversation copyWith({
    String? title,
    DateTime? updatedAt,
    List<ChatTurn>? turns,
    bool? isArchived,
    bool? isFavorite,
  }) =>
      Conversation(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        turns: turns ?? this.turns,
        isArchived: isArchived ?? this.isArchived,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'turns': turns.map((turn) => turn.toJson()).toList(),
        'isArchived': isArchived,
        'isFavorite': isFavorite,
      };

  factory Conversation.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('Conversa inválida no histórico.');
    }
    final data = Map<String, Object?>.from(json);
    final turns = data['turns'];
    if (turns is! List) {
      throw const FormatException('Lista de mensagens inválida.');
    }
    return Conversation(
      id: _requiredString(data, 'id'),
      title: _requiredString(data, 'title'),
      createdAt: DateTime.parse(_requiredString(data, 'createdAt')),
      updatedAt: DateTime.parse(_requiredString(data, 'updatedAt')),
      turns: turns.map(ChatTurn.fromJson).toList(),
      isArchived: data['isArchived'] == true,
      isFavorite: data['isFavorite'] == true,
    );
  }

  static String titleFor(String prompt, int attachmentCount) {
    if (prompt.trim().isEmpty) return '$attachmentCount arquivo(s) anexado(s)';
    final clean = prompt.trim().replaceAll(RegExp(r'\s+'), ' ');
    return clean.length <= 42 ? clean : '${clean.substring(0, 42)}…';
  }
}

String _requiredString(Map<String, Object?> data, String key) {
  final value = data[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Campo obrigatório "$key" ausente no histórico.');
  }
  return value;
}
