import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/aura_theme.dart';

/// Dessine et anime un sapin de Noël luxueux Aura Beauty :
/// - Particules lumineuses dorées en arrière-plan
/// - Silhouette de sapin stratifiée (vert sapin & reflets dorés)
/// - Guirlandes lumineuses qui s'allument progressivement
/// - Boules dorées, rose poudré et bordeaux
/// - Étoile dorée scintillante au sommet
/// - Cadeaux élégants au pied du sapin
class ChristmasTreePainter extends CustomPainter {
  /// Progression de l'apparition du sapin (0..1)
  final double treeProgress;

  /// Progression de l'illumination des guirlandes & boules (0..1)
  final double decorProgress;

  /// Progression continue du scintillement (0..1)
  final double sparklePhase;

  /// Progression des cadeaux au pied du sapin (0..1)
  final double giftsProgress;

  const ChristmasTreePainter({
    required this.treeProgress,
    required this.decorProgress,
    required this.sparklePhase,
    required this.giftsProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final treeTopY = size.height * 0.12;
    final treeBaseY = size.height * 0.82;
    final treeHeight = treeBaseY - treeTopY;

    // 1. Particules lumineuses dorées ambiantes
    _drawGoldSparkleParticles(canvas, size);

    if (treeProgress <= 0) return;

    // 2. Halo lumineux doux derrière le sapin
    final haloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AuraColors.champagneGold.withValues(alpha: 0.22 * treeProgress),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(centerX, treeTopY + treeHeight * 0.48),
              radius: size.width * 0.45,
            ),
          );
    canvas.drawCircle(
      Offset(centerX, treeTopY + treeHeight * 0.48),
      size.width * 0.45,
      haloPaint,
    );

    // 3. Tronc du sapin
    final trunkWidth = size.width * 0.08;
    final trunkHeight = size.height * 0.10 * treeProgress;
    final trunkRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, treeBaseY + trunkHeight * 0.35),
        width: trunkWidth,
        height: trunkHeight,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      trunkRect,
      Paint()..color = const Color(0xFF4B2E26).withValues(alpha: treeProgress),
    );

    // 4. Branches stratifiées du sapin (4 étages élégants)
    _drawTreeLayers(canvas, size, centerX, treeTopY, treeHeight);

    // 5. Guirlandes lumineuses qui s'allument progressivement
    if (decorProgress > 0) {
      _drawGarlands(canvas, size, centerX, treeTopY, treeHeight);
      _drawOrnaments(canvas, size, centerX, treeTopY, treeHeight);
    }

    // 6. Étoile dorée scintillante au sommet
    if (treeProgress > 0.4) {
      final starReveal = ((treeProgress - 0.4) / 0.6).clamp(0.0, 1.0);
      _drawTopStar(canvas, Offset(centerX, treeTopY - 4), starReveal);
    }

    // 7. Cadeaux élégants au pied du sapin
    if (giftsProgress > 0) {
      _drawLuxuryGifts(canvas, size, centerX, treeBaseY + 14);
    }
  }

  void _drawGoldSparkleParticles(Canvas canvas, Size size) {
    final rng = Random(17);
    for (var i = 0; i < 18; i++) {
      final px = rng.nextDouble() * size.width;
      final py = rng.nextDouble() * size.height;
      final twinkle = 0.3 + 0.7 * (0.5 + 0.5 * sin(sparklePhase * pi * 6 + i));
      final r = 1.2 + (i % 3) * 0.8;
      canvas.drawCircle(
        Offset(px, py),
        r,
        Paint()
          ..color = AuraColors.champagneGold.withValues(alpha: 0.45 * twinkle),
      );
    }
  }

  void _drawTreeLayers(
    Canvas canvas,
    Size size,
    double centerX,
    double topY,
    double height,
  ) {
    final layers = [
      (yStart: 0.00, yEnd: 0.34, halfWidth: size.width * 0.17),
      (yStart: 0.22, yEnd: 0.58, halfWidth: size.width * 0.25),
      (yStart: 0.44, yEnd: 0.80, halfWidth: size.width * 0.33),
      (yStart: 0.64, yEnd: 1.00, halfWidth: size.width * 0.40),
    ];

    for (var i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      // Apparition progressive du bas vers le haut
      final order = (layers.length - 1 - i) / layers.length;
      final localReveal = ((treeProgress - order * 0.35) / 0.65).clamp(
        0.0,
        1.0,
      );
      if (localReveal <= 0) continue;

      final y0 = topY + height * layer.yStart;
      final y1 = topY + height * layer.yEnd;
      final hw = layer.halfWidth * localReveal;

      final path = Path()
        ..moveTo(centerX, y0)
        ..quadraticBezierTo(
          centerX - hw * 0.45,
          (y0 + y1) / 2,
          centerX - hw,
          y1,
        )
        ..quadraticBezierTo(centerX, y1 + 10 * localReveal, centerX + hw, y1)
        ..quadraticBezierTo(centerX + hw * 0.45, (y0 + y1) / 2, centerX, y0)
        ..close();

      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF2D5C4B).withValues(alpha: localReveal),
            AuraColors.pineGreen.withValues(alpha: localReveal),
            const Color(0xFF17332A).withValues(alpha: localReveal),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTRB(centerX - hw, y0, centerX + hw, y1));

      canvas.drawPath(path, paint);

      // Fin liseré champagne subtil sur les branches
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = AuraColors.champagneGold.withValues(
            alpha: 0.25 * localReveal,
          ),
      );
    }
  }

  void _drawGarlands(
    Canvas canvas,
    Size size,
    double centerX,
    double topY,
    double height,
  ) {
    final garlandLevels = [
      (y: 0.30, hw: size.width * 0.14),
      (y: 0.54, hw: size.width * 0.22),
      (y: 0.76, hw: size.width * 0.30),
      (y: 0.94, hw: size.width * 0.36),
    ];

    for (var l = 0; l < garlandLevels.length; l++) {
      final level = garlandLevels[l];
      final y = topY + height * level.y;
      final start = Offset(centerX - level.hw * 0.85, y - 6);
      final control = Offset(centerX, y + 12);
      final end = Offset(centerX + level.hw * 0.85, y - 4);

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

      // Fil doré fin
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = AuraColors.champagneGold.withValues(
            alpha: 0.55 * decorProgress,
          ),
      );

      // Petites ampoules qui s'allument progressivement de gauche à droite
      const bulbsPerRow = 7;
      for (var b = 0; b < bulbsPerRow; b++) {
        final t = b / (bulbsPerRow - 1);
        final bulbThreshold = (l * 0.18 + t * 0.25).clamp(0.0, 0.9);
        final bulbOn = ((decorProgress - bulbThreshold) / 0.2).clamp(0.0, 1.0);
        if (bulbOn <= 0) continue;

        final pt = _quadBezierPoint(start, control, end, t);
        final twinkle = 0.65 + 0.35 * sin(sparklePhase * pi * 8 + l * 2 + b);

        // Halo doré
        canvas.drawCircle(
          pt,
          5.5 * bulbOn,
          Paint()
            ..color = AuraColors.champagneGold.withValues(
              alpha: 0.30 * bulbOn * twinkle,
            ),
        );
        // Cœur lumineux ivoire
        canvas.drawCircle(
          pt,
          2.2 * bulbOn,
          Paint()
            ..color = AuraColors.ivoryWhite.withValues(
              alpha: 0.95 * bulbOn * twinkle,
            ),
        );
      }
    }
  }

  void _drawOrnaments(
    Canvas canvas,
    Size size,
    double centerX,
    double topY,
    double height,
  ) {
    // Boules dorées, rose poudré et bordeaux harmonieusement réparties
    final ornaments = [
      (dx: -0.05, dy: 0.25, color: AuraColors.champagneGold, r: 5.5),
      (dx: 0.06, dy: 0.32, color: AuraColors.powderRose, r: 5.0),
      (dx: -0.12, dy: 0.45, color: AuraColors.deepBurgundy, r: 6.2),
      (dx: 0.03, dy: 0.48, color: AuraColors.champagneGold, r: 5.8),
      (dx: 0.14, dy: 0.52, color: AuraColors.powderRose, r: 5.5),
      (dx: -0.18, dy: 0.66, color: AuraColors.champagneGold, r: 6.5),
      (dx: -0.04, dy: 0.69, color: AuraColors.powderRose, r: 6.0),
      (dx: 0.10, dy: 0.67, color: AuraColors.deepBurgundy, r: 6.2),
      (dx: 0.20, dy: 0.72, color: AuraColors.champagneGold, r: 5.8),
      (dx: -0.23, dy: 0.87, color: AuraColors.powderRose, r: 6.5),
      (dx: -0.09, dy: 0.89, color: AuraColors.deepBurgundy, r: 6.8),
      (dx: 0.07, dy: 0.88, color: AuraColors.champagneGold, r: 6.5),
      (dx: 0.22, dy: 0.86, color: AuraColors.powderRose, r: 6.0),
    ];

    for (var i = 0; i < ornaments.length; i++) {
      final o = ornaments[i];
      final reveal = ((decorProgress - i * 0.04) / 0.35).clamp(0.0, 1.0);
      if (reveal <= 0) continue;

      final pos = Offset(centerX + size.width * o.dx, topY + height * o.dy);
      final radius = o.r * reveal;
      final shimmer = 0.75 + 0.25 * sin(sparklePhase * pi * 6 + i);

      canvas.drawCircle(
        pos,
        radius,
        Paint()..color = o.color.withValues(alpha: reveal),
      );
      // Reflet spéculaire luxe
      canvas.drawCircle(
        Offset(pos.dx - radius * 0.32, pos.dy - radius * 0.32),
        radius * 0.28,
        Paint()..color = Colors.white.withValues(alpha: 0.7 * shimmer * reveal),
      );
    }
  }

  void _drawTopStar(Canvas canvas, Offset center, double reveal) {
    final pulse = 0.88 + 0.18 * sin(sparklePhase * pi * 6);
    final outerR = 16.0 * reveal * pulse;
    final innerR = 6.5 * reveal * pulse;

    // Halo doré scintillant
    canvas.drawCircle(
      center,
      outerR * 1.9,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AuraColors.champagneGold.withValues(alpha: 0.65 * reveal),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: outerR * 1.9)),
    );

    final starPath = Path();
    const points = 5;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -pi / 2 + i * pi / points;
      final pt = Offset(center.dx + cos(angle) * r, center.dy + sin(angle) * r);
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();

    canvas.drawPath(
      starPath,
      Paint()..color = AuraColors.champagneGold.withValues(alpha: reveal),
    );
    canvas.drawCircle(
      center,
      3.5 * reveal,
      Paint()..color = AuraColors.ivoryWhite.withValues(alpha: 0.9 * reveal),
    );
  }

  void _drawLuxuryGifts(
    Canvas canvas,
    Size size,
    double centerX,
    double baseY,
  ) {
    final slideUp = (1.0 - giftsProgress) * 14.0;
    final alpha = giftsProgress.clamp(0.0, 1.0);

    _drawSingleGift(
      canvas,
      rect: Rect.fromLTWH(centerX - 66, baseY - 22 + slideUp, 36, 28),
      boxColor: AuraColors.deepBurgundy.withValues(alpha: alpha),
      ribbonColor: AuraColors.champagneGold.withValues(alpha: alpha),
    );
    _drawSingleGift(
      canvas,
      rect: Rect.fromLTWH(centerX - 24, baseY - 18 + slideUp, 44, 24),
      boxColor: AuraColors.creamBeige.withValues(alpha: alpha),
      ribbonColor: AuraColors.deepBurgundy.withValues(alpha: alpha),
    );
    _drawSingleGift(
      canvas,
      rect: Rect.fromLTWH(centerX + 26, baseY - 24 + slideUp, 38, 30),
      boxColor: AuraColors.powderRose.withValues(alpha: alpha),
      ribbonColor: AuraColors.champagneGold.withValues(alpha: alpha),
    );
  }

  void _drawSingleGift(
    Canvas canvas, {
    required Rect rect,
    required Color boxColor,
    required Color ribbonColor,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    canvas.drawRRect(rrect, Paint()..color = boxColor);

    // Ruban vertical + horizontal
    final ribbonPaint = Paint()..color = ribbonColor;
    canvas.drawRect(
      Rect.fromCenter(center: rect.center, width: 5, height: rect.height),
      ribbonPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(center: rect.center, width: rect.width, height: 4.5),
      ribbonPaint,
    );

    // Petit nœud sur le couvercle
    canvas.drawCircle(
      Offset(rect.center.dx - 4, rect.top - 2),
      3.2,
      ribbonPaint,
    );
    canvas.drawCircle(
      Offset(rect.center.dx + 4, rect.top - 2),
      3.2,
      ribbonPaint,
    );
  }

  Offset _quadBezierPoint(Offset p0, Offset p1, Offset p2, double t) {
    final inv = 1.0 - t;
    return Offset(
      inv * inv * p0.dx + 2 * inv * t * p1.dx + t * t * p2.dx,
      inv * inv * p0.dy + 2 * inv * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  bool shouldRepaint(covariant ChristmasTreePainter oldDelegate) =>
      oldDelegate.treeProgress != treeProgress ||
      oldDelegate.decorProgress != decorProgress ||
      oldDelegate.sparklePhase != sparklePhase ||
      oldDelegate.giftsProgress != giftsProgress;
}
