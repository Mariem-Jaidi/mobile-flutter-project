import 'package:flutter/material.dart';

/// Palette visuelle et thème centralisé d'Aura Beauty.
/// Conserve l'identité rose élégante existante tout en l'enrichissant
/// d'une palette luxe et festive (bordeaux, doré champagne, ivoire, sapin).
class AuraColors {
  AuraColors._();

  // Couleurs historiques d'Aura Beauty (conservées)
  static const Color primaryRose = Color(0xFFB84A62);
  static const Color softBlushBackground = Color(0xFFFDF7F8);
  static const Color deepEspresso = Color(0xFF2B1E22);
  static const Color mutedText = Color(0xFF7D666C);
  static const Color softBorder = Color(0xFFF0DDE1);

  // Palette luxe & Christmas Edition
  static const Color deepBurgundy = Color(0xFF722F37);
  static const Color darkBurgundy = Color(0xFF4A1525);
  static const Color powderRose = Color(0xFFD8A7B1);
  static const Color creamBeige = Color(0xFFF8F2E9);
  static const Color champagneGold = Color(0xFFD4AF70);
  static const Color ivoryWhite = Color(0xFFFFFCF7);
  static const Color pineGreen = Color(0xFF244A3D);

  // Couleurs fonctionnelles
  static const Color successGreen = Color(0xFF246B45);
  static const Color errorRed = Color(0xFFB83232);
}

/// Dégradés et ombres réutilisables pour une finition cosmétique haut de gamme.
class AuraStyles {
  AuraStyles._();

  static const LinearGradient burgundyLuxuryGradient = LinearGradient(
    colors: [
      AuraColors.darkBurgundy,
      AuraColors.deepBurgundy,
      Color(0xFF8C3B49),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient roseSignatureGradient = LinearGradient(
    colors: [AuraColors.primaryRose, AuraColors.powderRose],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient champagneGradient = LinearGradient(
    colors: [Color(0xFFE6C88C), AuraColors.champagneGold, Color(0xFFB88E4A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pineFestiveGradient = LinearGradient(
    colors: [Color(0xFF1A382E), AuraColors.pineGreen, Color(0xFF2F5E4E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> softCardShadow([Color? tint]) => [
    BoxShadow(
      color: (tint ?? AuraColors.deepBurgundy).withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> goldGlowShadow([double opacity = 0.28]) => [
    BoxShadow(
      color: AuraColors.champagneGold.withValues(alpha: opacity),
      blurRadius: 18,
      spreadRadius: 1,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Construit le ThemeData global de l'application Aura Beauty.
ThemeData buildAuraTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AuraColors.deepBurgundy,
    primary: AuraColors.deepBurgundy,
    secondary: AuraColors.champagneGold,
    tertiary: AuraColors.pineGreen,
    surface: AuraColors.ivoryWhite,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AuraColors.ivoryWhite,
    appBarTheme: const AppBarTheme(
      backgroundColor: AuraColors.ivoryWhite,
      foregroundColor: AuraColors.deepEspresso,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AuraColors.deepEspresso,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AuraColors.softBorder),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AuraColors.deepBurgundy,
        foregroundColor: AuraColors.ivoryWhite,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AuraColors.deepBurgundy,
        side: const BorderSide(color: AuraColors.champagneGold),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AuraColors.darkBurgundy,
      contentTextStyle: const TextStyle(
        color: AuraColors.ivoryWhite,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Transition fluide personnalisée (Fade + léger Slide vertical) entre les écrans.
class AuraPageRoute<T> extends PageRouteBuilder<T> {
  AuraPageRoute({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );
}
