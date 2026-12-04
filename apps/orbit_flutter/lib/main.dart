import 'package:flutter/material.dart';

import 'app.dart';
import 'services/conversation_store.dart';
import 'services/orbit_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = await createOrbitAuthService();
  runApp(
    OrbitApp(
      store: SharedPreferencesConversationStore(),
      authService: authService,
      storeForUser: (user) =>
          SharedPreferencesConversationStore(userId: user?.uid),
    ),
  );
}
