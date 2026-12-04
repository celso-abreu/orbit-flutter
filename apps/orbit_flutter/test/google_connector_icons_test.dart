import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/app.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

void main() {
  testWidgets('os oito ícones oficiais dos conectores carregam', (
    tester,
  ) async {
    const assets = [
      'assets/google_2026/gmail.svg',
      'assets/google_2026/drive.svg',
      'assets/google_2026/calendar.svg',
      'assets/google_2026/contacts.png',
      'assets/google_2026/docs.svg',
      'assets/google_2026/sheets.svg',
      'assets/google_2026/tasks.svg',
      'assets/google_2026/youtube.svg',
    ];

    for (final asset in assets) {
      final isSvg = asset.endsWith('.svg');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: isSvg ? SvgPicture.asset(asset) : Image.asset(asset),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: asset);
      expect(
        find.byType(isSvg ? SvgPicture : Image),
        findsOneWidget,
        reason: asset,
      );
    }
  });

  testWidgets('Contatos usa a arte atual na tela de conectores', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _EmptyConversationStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Google Contatos'));
    await tester.pumpAndSettle();

    final contacts = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/google_2026/contacts.png',
      description: 'Image com assets/google_2026/contacts.png',
    );
    expect(contacts, findsOneWidget);
    expect(tester.getSize(contacts), const Size(24, 24));
    expect(find.byType(SvgPicture), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _EmptyConversationStore implements ConversationStore {
  @override
  Future<List<Conversation>> load() async => [];

  @override
  Future<void> save(List<Conversation> conversations) async {}
}
