import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Google Workspace 2026 connector icons load', (tester) async {
    const assets = [
      'assets/google_2026/gmail.svg',
      'assets/google_2026/drive.svg',
      'assets/google_2026/calendar.svg',
      'assets/google_2026/docs.svg',
      'assets/google_2026/sheets.svg',
      'assets/google_2026/tasks.svg',
      'assets/google_2026/google_g.svg',
    ];

    for (final asset in assets) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SvgPicture.asset(asset)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: asset);
      expect(find.byType(SvgPicture), findsOneWidget, reason: asset);
    }
  });
}
