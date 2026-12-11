import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/aura_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Couleurs historiques conservées pour compatibilité
  static const Color primaryRose = AuraColors.primaryRose;
  static const Color softBlushBackground = AuraColors.softBlushBackground;
  static const Color deepEspresso = AuraColors.deepEspresso;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aura Beauty',
      debugShowCheckedModeBanner: false,
      theme: buildAuraTheme(),
      home: const HomeScreen(),
    );
  }
}
