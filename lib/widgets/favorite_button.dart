import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/aura_theme.dart';

/// Bouton cœur contrôlé par son parent avec animation Scale/Bounce
/// et petite pluie de particules lumineuses lors de l'ajout aux favoris.
class FavoriteButton extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final bool hasBackground;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.hasBackground = false,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
  }

  @override
  void didUpdateWidget(covariant FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFavorite && widget.isFavorite) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.isFavorite) {
      _burstController.forward(from: 0);
    }
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final animatedHeart = AnimatedBuilder(
      animation: _burstController,
      builder: (context, child) {
        final t = _burstController.value;
        // Rebond fluide 1.0 -> 1.28 -> 1.0
        final scale = t == 0 ? 1.0 : 1.0 + sin(t * pi) * 0.28;

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (t > 0 && t < 1)
              SizedBox(
                width: 36,
                height: 36,
                child: CustomPaint(painter: _HeartSparklePainter(progress: t)),
              ),
            Transform.scale(scale: scale, child: child),
          ],
        );
      },
      child: Icon(
        widget.isFavorite
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded,
        color: widget.isFavorite
            ? const Color(0xFFD63B5C)
            : AuraColors.mutedText,
        size: 20,
      ),
    );

    if (!widget.hasBackground) {
      return IconButton(
        onPressed: _handleTap,
        icon: animatedHeart,
        tooltip: widget.isFavorite
            ? 'Retirer des favoris'
            : 'Ajouter aux favoris',
      );
    }

    return Material(
      color: AuraColors.ivoryWhite.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _handleTap,
        child: Padding(padding: const EdgeInsets.all(7), child: animatedHeart),
      ),
    );
  }
}

class _HeartSparklePainter extends CustomPainter {
  final double progress;

  const _HeartSparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const particleCount = 6;
    final maxDist = size.width * 0.48;
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    for (var i = 0; i < particleCount; i++) {
      final angle = (2 * pi / particleCount) * i - pi / 2;
      final dist = 8 + progress * maxDist;
      final pt = Offset(
        center.dx + cos(angle) * dist,
        center.dy + sin(angle) * dist,
      );
      final color = i.isEven
          ? const Color(0xFFD63B5C)
          : AuraColors.champagneGold;
      canvas.drawCircle(
        pt,
        2.2 * fade,
        Paint()..color = color.withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeartSparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
