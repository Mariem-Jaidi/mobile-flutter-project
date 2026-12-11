import 'package:flutter/material.dart';

import '../theme/aura_theme.dart';
import 'christmas_tree_painter.dart';
import 'snowfall_overlay.dart';

/// Expérience immersive plein écran (4,6 secondes) jouée au lancement festif
/// ou relancée via l'icône sapin dans l'en-tête.
///
/// La musique de Noël est gérée au niveau de [HomeScreen] afin de continuer
/// de manière fluide pendant ET après l'intro lors de la visite de la boutique.
class ChristmasIntroOverlay extends StatefulWidget {
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;
  final VoidCallback onFinished;

  const ChristmasIntroOverlay({
    super.key,
    required this.soundEnabled,
    required this.onSoundChanged,
    required this.onFinished,
  });

  @override
  State<ChristmasIntroOverlay> createState() => _ChristmasIntroOverlayState();
}

class _ChristmasIntroOverlayState extends State<ChristmasIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late bool _soundOn;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _soundOn = widget.soundEnabled;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finishIntro();
      }
    });

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ChristmasIntroOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.soundEnabled != widget.soundEnabled) {
      _soundOn = widget.soundEnabled;
    }
  }

  void _toggleSound() {
    setState(() => _soundOn = !_soundOn);
    widget.onSoundChanged(_soundOn);
  }

  void _finishIntro() {
    if (_completed) return;
    _completed = true;
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    );
    final treeReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.48, curve: Curves.easeOutCubic),
    );
    final decorReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.65, curve: Curves.easeInOut),
    );
    final giftsReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.40, 0.62, curve: Curves.easeOutBack),
    );
    final textReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.74, curve: Curves.easeOutCubic),
    );
    final exitFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.86, 1.0, curve: Curves.easeIn),
    );

    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final overallOpacity = (1.0 - exitFade.value).clamp(0.0, 1.0);

          return Opacity(
            opacity: overallOpacity,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AuraColors.darkBurgundy.withValues(
                      alpha: 0.94 + 0.06 * bgReveal.value,
                    ),
                    AuraColors.deepBurgundy,
                    const Color(0xFF3A0F1D),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Flocons de neige animés (synchronisés avec la timeline)
                  SnowfallOverlay(
                    flakeCount: 42,
                    color: AuraColors.ivoryWhite,
                    externalProgress: _controller,
                  ),

                  // Contenu central : Sapin animé + Branding Aura Beauty
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          // Barre supérieure : bouton Son + bouton Passer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _glassActionButton(
                                tooltip: _soundOn
                                    ? 'Couper la musique'
                                    : 'Activer la musique',
                                icon: _soundOn
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                label: _soundOn ? 'Son activé' : 'Muet',
                                onTap: _toggleSound,
                              ),
                              _glassActionButton(
                                tooltip: 'Passer l\'animation',
                                icon: Icons.close_rounded,
                                label: 'Passer',
                                onTap: _finishIntro,
                              ),
                            ],
                          ),

                          const Spacer(),

                          // Sapin de Noël animé en CustomPainter
                          SizedBox(
                            width: 260,
                            height: 270,
                            child: CustomPaint(
                              painter: ChristmasTreePainter(
                                treeProgress: treeReveal.value,
                                decorProgress: decorReveal.value,
                                sparklePhase: _controller.value,
                                giftsProgress: giftsReveal.value,
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Logo Aura Beauty + Merry Christmas (3e seconde)
                          Opacity(
                            opacity: textReveal.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: 0.86 + 0.14 * textReveal.value,
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: AuraColors.champagneGold
                                            .withValues(alpha: 0.65),
                                      ),
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.auto_awesome,
                                          size: 15,
                                          color: AuraColors.champagneGold,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'AURA BEAUTY',
                                          style: TextStyle(
                                            color: AuraColors.champagneGold,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 2.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Merry Christmas',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AuraColors.ivoryWhite,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'La magie des fêtes commence avec Aura Beauty',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AuraColors.creamBeige.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 14.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Spacer(),

                          // Fine barre de progression dorée
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 140,
                              height: 3,
                              child: LinearProgressIndicator(
                                value: _controller.value,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  AuraColors.champagneGold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _glassActionButton({
    required String tooltip,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AuraColors.champagneGold.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AuraColors.ivoryWhite),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AuraColors.ivoryWhite,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
