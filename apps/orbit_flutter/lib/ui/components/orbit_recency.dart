import 'package:flutter/material.dart';

import '../../models/conversation.dart';

/// Agrupa conversas por período de atualização, da mais recente para a mais
/// antiga. Usado em Recentes (barra lateral) e em Arquivadas, para que as duas
/// listas falem a mesma língua.
///
/// Grupos vazios são omitidos. A ordem dentro de cada grupo é preservada.
List<MapEntry<String, List<Conversation>>> groupByRecency(
  Iterable<Conversation> conversations, {
  DateTime? now,
}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final yesterday = today.subtract(const Duration(days: 1));
  final week = today.subtract(const Duration(days: 7));
  final month = today.subtract(const Duration(days: 30));
  final groups = <String, List<Conversation>>{
    'Hoje': [],
    'Ontem': [],
    'Últimos 7 dias': [],
    'Últimos 30 dias': [],
    'Mais antigas': [],
  };
  for (final conversation in conversations) {
    final day = DateUtils.dateOnly(conversation.updatedAt);
    final String key;
    if (!day.isBefore(today)) {
      key = 'Hoje';
    } else if (!day.isBefore(yesterday)) {
      key = 'Ontem';
    } else if (day.isAfter(week)) {
      key = 'Últimos 7 dias';
    } else if (day.isAfter(month)) {
      key = 'Últimos 30 dias';
    } else {
      key = 'Mais antigas';
    }
    groups[key]!.add(conversation);
  }
  return [
    for (final entry in groups.entries)
      if (entry.value.isNotEmpty) entry,
  ];
}

/// Data curta em PT-BR (`14 nov.`; com ano se não for o ano corrente).
String orbitShortDate(DateTime date, {DateTime? now}) {
  const months = [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'mai.',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];
  final reference = now ?? DateTime.now();
  final base = '${date.day} ${months[date.month - 1]}';
  return date.year == reference.year ? base : '$base ${date.year}';
}
