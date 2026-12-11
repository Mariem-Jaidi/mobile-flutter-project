import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/aura_theme.dart';

/// Petite icône de sapin de Noël élégante dans la barre supérieure,
/// dotée d'un doux scintillement doré pour relancer l'animation Christmas.
class TwinklingTreeButton extends StatefulWidget {
  final VoidCallback onPressed;

  const TwinklingTreeButton({super.key, required this.onPressed});

  @override
  State<TwinklingTreeButton> createState() => _TwinklingTreeButtonState();
}

class _TwinklingTreeButtonState extends State<TwinklingTreeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleController;

  @override
  void initState() {
    super.initState();
    // Scintillement doux fini à l'apparition (respecte la batterie et la fluidité)
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void dispose() {
    _twinkleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _twinkleController.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Relancer la magie de Noël',
      child: AnimatedBuilder(
        animation: _twinkleController,
        builder: (context, _) {
          final wave = sin(_twinkleController.value * pi * 2);
          final glowAlpha = 0.16 + 0.16 * wave.abs();
          final scale = 1.0 + 0.06 * wave.abs();

          return Transform.scale(
            scale: scale,
            child: InkWell(
              onTap: _handleTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AuraColors.pineGreen, Color(0xFF1A382E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: AuraColors.champagneGold.withValues(alpha: 0.85),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AuraColors.champagneGold.withValues(
                        alpha: glowAlpha,
                      ),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.park_rounded,
                      size: 19,
                      color: AuraColors.ivoryWhite,
                    ),
                    Positioned(
                      top: 4,
                      child: Icon(
                        Icons.star_rounded,
                        size: 8,
                        color: AuraColors.champagneGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
