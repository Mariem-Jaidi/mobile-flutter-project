import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../data/festive_data.dart';
import '../models/advent_day.dart';
import '../models/reward.dart';
import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';

/// Écran interactif "Spin & Win — La roue des cadeaux".
///
/// Principes techniques clés :
/// - La récompense gagnante est tirée au sort AVANT le lancement de l'animation
///   via [FestiveController.pickWeightedSegmentIndex].
/// - L'angle final de rotation est calculé mathématiquement pour que le segment
///   gagnant s'arrête exactement sous la flèche fixe en haut (angle -π/2).
/// - 1 participation gratuite par jour (persistée localement avec compte à rebours).
class SpinWinScreen extends StatefulWidget {
  final FestiveController controller;
  final ValueChanged<String>? onUsePromoCode;

  const SpinWinScreen({
    super.key,
    required this.controller,
    this.onUsePromoCode,
  });

  @override
  State<SpinWinScreen> createState() => _SpinWinScreenState();
}

class _SpinWinScreenState extends State<SpinWinScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wheelController;
  late final ConfettiController _confettiController;
  Timer? _countdownTimer;

  double _currentAngle = 0;
  double _startAngle = 0;
  double _targetAngle = 0;
  bool _isSpinning = false;
  int? _pendingWinnerIndex;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 1600),
    );
    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );

    _wheelController.addListener(() {
      final t = Curves.easeOutQuart.transform(_wheelController.value);
      setState(() {
        _currentAngle = _startAngle + (_targetAngle - _startAngle) * t;
      });
    });

    _wheelController.addStatusListener((status) async {
      if (status == AnimationStatus.completed && _pendingWinnerIndex != null) {
        final wonIndex = _pendingWinnerIndex!;
        _pendingWinnerIndex = null;
        final reward = await widget.controller.recordSpinWin(wonIndex);
        if (!mounted) return;
        setState(() => _isSpinning = false);
        _confettiController.play();
        await _showRewardDialog(reward);
      }
    });

    // Rafraîchit le compte à rebours toutes les secondes si déjà joué aujourd'hui
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !widget.controller.canSpinToday) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _wheelController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_isSpinning || !widget.controller.canSpinToday) return;

    final segments = FestiveData.spinSegments;
    final winnerIndex = widget.controller.pickWeightedSegmentIndex();
    final sweep = (2 * pi) / segments.length;

    // Chaque segment i est dessiné à partir de (-pi/2 + i * sweep), donc son centre est :
    //   segmentCenter = -pi/2 + (i + 0.5) * sweep.
    // Quand la roue tourne de `angle`, ce centre arrive à `segmentCenter + angle`.
    // Pour qu'il s'arrête exactement sous la flèche du haut (-pi/2), il faut :
    //   angle ≡ -(i + 0.5) * sweep (mod 2*pi).
    final desiredMod = (-(winnerIndex + 0.5) * sweep) % (2 * pi);
    final currentMod = _currentAngle % (2 * pi);
    var deltaToWinner = (desiredMod - currentMod) % (2 * pi);
    if (deltaToWinner < 0) deltaToWinner += 2 * pi;

    // On ajoute 6 tours complets pour une rotation réaliste et fluide (4,5 secondes)
    const fullSpins = 6;
    _startAngle = _currentAngle;
    _targetAngle = _currentAngle + fullSpins * 2 * pi + deltaToWinner;
    _pendingWinnerIndex = winnerIndex;

    setState(() => _isSpinning = true);
    _wheelController.forward(from: 0);
  }

  Future<void> _showRewardDialog(Reward reward) async {
    final expiryText = DateFormat('dd/MM/yyyy').format(reward.expiresAt);
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AuraColors.ivoryWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AuraColors.champagneGold, width: 1.4),
        ),
        icon: const Icon(
          Icons.auto_awesome,
          size: 46,
          color: AuraColors.champagneGold,
        ),
        title: Text(
          reward.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AuraColors.deepEspresso,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              reward.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AuraColors.mutedText,
                height: 1.4,
              ),
            ),
            if (reward.hasPromoCode) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AuraColors.creamBeige,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AuraColors.champagneGold),
                ),
                child: Text(
                  reward.promoCode!,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    color: AuraColors.deepBurgundy,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              '${reward.conditions}\nExpire le $expiryText',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                color: AuraColors.mutedText,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          if (reward.hasPromoCode && widget.onUsePromoCode != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                widget.onUsePromoCode!(reward.promoCode!);
              },
              child: const Text('Utiliser ma récompense'),
            ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuer mes achats'),
          ),
        ],
      ),
    );
  }

  String _formatCountdown(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '${h}h ${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spin & Win')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final canSpin = widget.controller.canSpinToday && !_isSpinning;
          final isFestive = widget.controller.isChristmasSeason;
          final countdown = _formatCountdown(
            widget.controller.timeUntilNextSpin,
          );
          final lastReward = widget.controller.lastSpinReward;

          return Stack(
            alignment: Alignment.topCenter,
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                children: [
                  const Text(
                    'Tournez la roue et découvrez votre surprise',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AuraColors.deepEspresso,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '1 participation gratuite par jour · Sans obligation d\'achat',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AuraColors.mutedText),
                  ),
                  const SizedBox(height: 20),

                  // Roue interactive avec flèche fixe en haut et bouton central
                  Center(
                    child: SizedBox(
                      width: 306,
                      height: 320,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Halo doré discret
                          Container(
                            width: 294,
                            height: 294,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: AuraStyles.goldGlowShadow(0.32),
                            ),
                          ),
                          // Roue tournante dessinée avec CustomPainter
                          Positioned(
                            top: 18,
                            child: Transform.rotate(
                              angle: _currentAngle,
                              child: SizedBox(
                                width: 288,
                                height: 288,
                                child: CustomPaint(
                                  painter: _SpinWheelPainter(
                                    segments: FestiveData.spinSegments,
                                    isFestive: isFestive,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Flèche fixe dorée au sommet
                          const Positioned(top: 2, child: _WheelPointer()),
                          // Bouton central "Tourner"
                          Positioned(
                            top: 122,
                            child: GestureDetector(
                              onTap: canSpin ? _spinWheel : null,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: canSpin
                                      ? AuraStyles.burgundyLuxuryGradient
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFF9C8B90),
                                            Color(0xFF7D6C71),
                                          ],
                                        ),
                                  border: Border.all(
                                    color: AuraColors.champagneGold,
                                    width: 3,
                                  ),
                                  boxShadow: AuraStyles.softCardShadow(
                                    AuraColors.darkBurgundy,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _isSpinning ? '...' : 'Tourner',
                                  style: const TextStyle(
                                    color: AuraColors.ivoryWhite,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Bouton principal ou compte à rebours
                  if (widget.controller.canSpinToday)
                    FilledButton.icon(
                      onPressed: canSpin ? _spinWheel : null,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(
                        _isSpinning
                            ? 'La roue tourne...'
                            : 'Tourner la roue gratuitement',
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AuraColors.creamBeige,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AuraColors.champagneGold.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Prochaine participation gratuite dans',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AuraColors.mutedText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            countdown,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AuraColors.deepBurgundy,
                              letterSpacing: 1.2,
                            ),
                          ),
                          if (lastReward != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Dernière récompense : ${lastReward.title}'
                              '${lastReward.hasPromoCode ? ' (${lastReward.promoCode})' : ''}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AuraColors.deepEspresso,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                  const SizedBox(height: 22),

                  // Transparence : probabilités et règles de participation
                  _buildRulesAndProbabilitiesCard(),
                ],
              ),

              ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 28,
                gravity: 0.22,
                colors: const [
                  AuraColors.champagneGold,
                  AuraColors.deepBurgundy,
                  AuraColors.powderRose,
                  AuraColors.pineGreen,
                  AuraColors.ivoryWhite,
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRulesAndProbabilitiesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AuraColors.softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.verified_outlined,
                size: 18,
                color: AuraColors.deepBurgundy,
              ),
              SizedBox(width: 8),
              Text(
                'Conditions & probabilités',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '• Jeu promotionnel gratuit limité à 1 lancer par jour.\n'
            '• Aucune obligation d\'achat et aucun gain en argent réel.\n'
            '• Les codes obtenus sont sauvegardés dans « Mes récompenses ».\n'
            '• Version locale de démonstration (validation serveur requise en production).',
            style: TextStyle(
              fontSize: 12,
              color: AuraColors.mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final seg in FestiveData.spinSegments)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AuraColors.creamBeige,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${seg.title} · ${widget.controller.probabilityPercentForSegment(seg).toStringAsFixed(0)} %',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AuraColors.deepEspresso,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Peintre CustomPainter de la roue de luxe Aura Beauty (8 segments).
class _SpinWheelPainter extends CustomPainter {
  final List<SpinSegmentConfig> segments;
  final bool isFestive;

  const _SpinWheelPainter({required this.segments, required this.isFestive});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final sweep = (2 * pi) / segments.length;

    final palette = isFestive
        ? const [
            AuraColors.deepBurgundy,
            AuraColors.creamBeige,
            AuraColors.pineGreen,
            AuraColors.powderRose,
            AuraColors.darkBurgundy,
            AuraColors.champagneGold,
            AuraColors.pineGreen,
            AuraColors.creamBeige,
          ]
        : const [
            AuraColors.deepBurgundy,
            AuraColors.creamBeige,
            AuraColors.powderRose,
            AuraColors.champagneGold,
            AuraColors.darkBurgundy,
            AuraColors.creamBeige,
            AuraColors.powderRose,
            AuraColors.deepBurgundy,
          ];

    for (var i = 0; i < segments.length; i++) {
      final startAngle = -pi / 2 + i * sweep;
      final bgColor = palette[i % palette.length];
      final isLight = bgColor.computeLuminance() > 0.55;

      // Segment coloré
      final segmentPaint = Paint()..color = bgColor;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        segmentPaint,
      );

      // Séparation dorée fine entre les segments
      final lineEnd = Offset(
        center.dx + cos(startAngle) * radius,
        center.dy + sin(startAngle) * radius,
      );
      canvas.drawLine(
        center,
        lineEnd,
        Paint()
          ..color = AuraColors.champagneGold.withValues(alpha: 0.75)
          ..strokeWidth = 1.4,
      );

      // Libellé centré sur le rayon du segment
      final midAngle = startAngle + sweep / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle + pi / 2);

      final textPainter = TextPainter(
        text: TextSpan(
          text: segments[i].shortLabel,
          style: TextStyle(
            color: isLight ? AuraColors.darkBurgundy : AuraColors.ivoryWhite,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 66);

      textPainter.paint(canvas, Offset(-textPainter.width / 2, -radius * 0.77));
      canvas.restore();
    }

    // Bordure extérieure dorée + petits points lumineux
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = AuraColors.champagneGold,
    );

    const studs = 16;
    for (var i = 0; i < studs; i++) {
      final angle = i * (2 * pi / studs);
      final pt = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );
      canvas.drawCircle(pt, 2.3, Paint()..color = AuraColors.ivoryWhite);
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter oldDelegate) =>
      oldDelegate.isFestive != isFestive;
}

/// Flèche fixe dorée pointant le segment gagnant au sommet de la roue.
class _WheelPointer extends StatelessWidget {
  const _WheelPointer();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(30, 30), painter: _PointerPainter());
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(4, 4)
      ..lineTo(size.width - 4, 4)
      ..close();

    canvas.drawPath(path, Paint()..color = AuraColors.champagneGold);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AuraColors.darkBurgundy,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
