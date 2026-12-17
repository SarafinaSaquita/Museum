
import 'package:flutter/material.dart';

import 'pages/main_shell.dart';
import 'theme/app_theme.dart';
import 'data/favorite_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FavoriteStore.instance.load();

  runApp(const MuseumExplorerApp());
}

// Widget root aplikasi
class MuseumExplorerApp extends StatelessWidget {
  const MuseumExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Museum Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MainShell(),
    );
  }
}
