import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:game_1/screen/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ColorCrushApp());
}

class ColorCrushApp extends StatelessWidget {
  const ColorCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Color Crush',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
