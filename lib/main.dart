import 'package:flutter/material.dart';
import 'services/audio_service.dart';
import 'screens/home_screen.dart';

void main() {
  // Ensure the audio service is initialized before runApp.
  AudioService.global;
  runApp(const PeterApp());
}

class PeterApp extends StatelessWidget {
  const PeterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PETER Music',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF9B7BFF),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF9B7BFF),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
