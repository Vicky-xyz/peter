import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/music_provider.dart';
import 'screens/shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final theme = ThemeController();
  final music = MusicProvider();
  await theme.load();
  await music.init();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: theme),
      ChangeNotifierProvider.value(value: music),
    ],
    child: const PeterApp(),
  ));
}

class PeterApp extends StatelessWidget {
  const PeterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeController>();
    return MaterialApp(
      title: 'PETER',
      debugShowCheckedModeBanner: false,
      theme: t.data,
      home: const Shell(),
    );
  }
}
