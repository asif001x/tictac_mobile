import 'package:flutter/material.dart';

import 'screens/arena_screen.dart';
import 'services/storage_service.dart';
import 'state/arena_controller.dart';
import 'theme/arena_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();
  final controller = ArenaController(storage: storage);
  runApp(OxArenaApp(controller: controller));
}

class OxArenaApp extends StatelessWidget {
  const OxArenaApp({super.key, required this.controller});

  final ArenaController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'OX Arena — Tic Tac Toe',
          debugShowCheckedModeBanner: false,
          theme: buildArenaTheme(false),
          darkTheme: buildArenaTheme(true),
          themeMode: controller.settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: ArenaScreen(controller: controller),
        );
      },
    );
  }
}
