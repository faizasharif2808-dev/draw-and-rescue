import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash.dart';
import 'services/progress.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await Progress.init();
  // Pauses the music when the app goes to the background.
  await FlameAudio.bgm.initialize();
  runApp(
    MaterialApp(
      title: 'Draw and Rescue',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Fredoka', colorSchemeSeed: Colors.orange),
      home: const SplashScreen(),
    ),
  );
}