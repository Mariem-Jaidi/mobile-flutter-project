import 'dart:math';

import 'package:flutter/material.dart';

/// Modèle léger d'un flocon de neige pour l'animation CustomPainter.
class _Snowflake {
  final double initialX; // position horizontale normalisée (0..1)
  final double initialY; // position verticale normalisée (0..1)
  final double radius; // taille en pixels (donne l'effet de profondeur)
  final double speed; // vitesse de chute
  final double opacity; // transparence selon la profondeur
  final double swayAmplitude; // oscillation gauche/droite
  final double swayPhase; // décalage de phase
  final bool
  isCrystal; // dessine une petite étoile de neige pour les gros flocons

  const _Snowflake({
    required this.initialX,
    required this.initialY,
    required this.radius,
    required this.speed,
    required this.opacity,
    required this.swayAmplitude,
    required this.swayPhase,
    required this.isCrystal,
  });
}

/// Système optimisé de particules de flocons de neige.
/// - [color] : couleur principale des flocons.
/// - [rimColor] : léger contour/halo optionnel pour rester parfaitement visible
///   sur les fonds clairs (ivoire / crème) comme sur les fonds sombres (bordeaux).
class SnowfallOverlay extends StatefulWidget {
  final int flakeCount;
  final Color color;
  final Color? rimColor;
  final Animation<double>? externalProgress;
  final bool continuous;

  const SnowfallOverlay({
    super.key,
    this.flakeCount = 36,
    this.color = Colors.white,
    this.rimColor,
    this.externalProgress,
    this.continuous = false,
  });

  @override
  State<SnowfallOverlay> createState() => _SnowfallOverlayState();
}

class _SnowfallOverlayState extends State<SnowfallOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _internalController;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    _flakes = _generateFlakes(widget.flakeCount.clamp(8, 52));

    if (widget.externalProgress == null) {
      _internalController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 9),
      );
      if (widget.continuous) {
        _internalController!.repeat();
      } else {
        _internalController!.forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant SnowfallOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_internalController != null &&
        oldWidget.continuous != widget.continuous) {
      if (widget.continuous) {
        _internalController!.repeat();
      } else {
        _internalController!.stop();
      }
    }
  }

  List<_Snowflake> _generateFlakes(int count) {
    final rng = Random(42);
    return List.generate(count, (index) {
      // Profondeur simulée : les flocons plus proches sont plus grands et plus rapides
      final depth = rng.nextDouble();
      return _Snowflake(
        initialX: rng.nextDouble(),
        initialY: rng.nextDouble(),
        radius: 1.6 + depth * 3.2,
        speed: 0.4 + depth * 0.85,
        opacity: 0.35 + depth * 0.55,
        swayAmplitude: 8.0 + (1 - depth) * 14.0,
        swayPhase: rng.nextDouble() * pi * 2,
        isCrystal: depth > 0.72,
      );
    });
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final animation = widget.externalProgress ?? _internalController!;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          return CustomPaint(
            painter: _SnowfallPainter(
              flakes: _flakes,
              progress: disableAnimations ? 0.2 : animation.value,
              color: widget.color,
              rimColor: widget.rimColor,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _SnowfallPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double progress;
  final Color color;
  final Color? rimColor;

  const _SnowfallPainter({
    required this.flakes,
    required this.progress,
    required this.color,
    this.rimColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final flake in flakes) {
      // Progression verticale fluide avec réapparition douce en haut
      final yNorm = (flake.initialY + progress * flake.speed * 1.4) % 1.0;
      final y = yNorm * size.height;

      // Légère dérive sinusoïdale de gauche à droite
      final sway =
          sin(progress * pi * 4 + flake.swayPhase) * flake.swayAmplitude;
      var x = (flake.initialX * size.width + sway) % size.width;
      if (x < 0) x += size.width;

      // Disparition naturelle en bas de l'écran et apparition douce en haut
      double edgeFade = 1.0;
      if (yNorm < 0.08) {
        edgeFade = yNorm / 0.08;
      } else if (yNorm > 0.86) {
        edgeFade = (1.0 - yNorm) / 0.14;
      }

      final alpha = (flake.opacity * edgeFade).clamp(0.0, 1.0);
      final center = Offset(x, y);

      // Halo subtil pour garantir la lisibilité sur fond clair (ivoire/crème)
      if (rimColor != null) {
        fillPaint.color = rimColor!.withValues(alpha: alpha * 0.45);
        canvas.drawCircle(center, flake.radius + 1.1, fillPaint);
      }

      if (flake.isCrystal) {
        // Petit cristal de neige à 6 branches pour les flocons au premier plan
        strokePaint
          ..color = (rimColor ?? color).withValues(alpha: alpha * 0.85)
          ..strokeWidth = 1.1;
        final arm = flake.radius * 1.35;
        for (var i = 0; i < 3; i++) {
          final angle = i * (pi / 3) + progress * pi;
          final dx = cos(angle) * arm;
          final dy = sin(angle) * arm;
          canvas.drawLine(
            Offset(center.dx - dx, center.dy - dy),
            Offset(center.dx + dx, center.dy + dy),
            strokePaint,
          );
        }
        fillPaint.color = color.withValues(alpha: alpha);
        canvas.drawCircle(center, flake.radius * 0.5, fillPaint);
      } else {
        fillPaint.color = color.withValues(alpha: alpha);
        canvas.drawCircle(center, flake.radius, fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
