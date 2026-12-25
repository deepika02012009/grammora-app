import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'screens/registration_screen.dart';
import 'services/api_client.dart';
import 'services/local_storage_service.dart';
import 'state/grammora_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final apiClient = GrammoraApiClient();
  final controller = GrammoraController(
    storage: storage,
    apiClient: apiClient,
  );
  await controller.initialize();
  runApp(GrammoraApp(controller: controller));
}

/// Top-level Grammora application widget with Material 3 light/dark themes.
class GrammoraApp extends StatelessWidget {
  const GrammoraApp({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Grammora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: controller.shouldShowAuthGate
              ? RegistrationScreen(controller: controller)
              : AppShell(controller: controller),
        );
      },
    );
  }
}
