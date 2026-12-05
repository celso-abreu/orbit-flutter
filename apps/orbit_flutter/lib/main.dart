import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app.dart';
import 'services/conversation_store.dart';
import 'services/model_settings_store.dart';
import 'services/orbit_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mantém apenas as famílias Lucide realmente desenhadas no APK (no-op em
  // runtime; vale para builds release e web).
  LucideIcons.forceCompileTimeTreeShaking();
  // O login foi removido: o app abre direto no workspace. O serviço Google é
  // opcional e serve apenas aos conectores.
  final authService = await createOrbitAuthService();
  await loadOrbitIconFonts();
  runApp(
    OrbitApp(
      store: SharedPreferencesConversationStore(),
      authService: authService,
      modelStore: SharedPreferencesModelSettingsStore(),
    ),
  );
}

/// Carrega as fontes de ícones locais antes do primeiro frame. Em produção o
/// manifesto do Flutter já registra as famílias; o carregamento explícito
/// garante as métricas corretas também em testes widget.
Future<void> loadOrbitIconFonts() async {
  const families = [
    ('OrbitLuminousSymbols', 'assets/fonts/orbit_luminous_symbols.ttf'),
    ('OrbitGoogleSymbols', 'assets/fonts/orbit_google_symbols.ttf'),
  ];
  for (final (family, asset) in families) {
    final data = await rootBundle.load(asset);
    await (FontLoader(family)..addFont(Future.value(data))).load();
  }
}
