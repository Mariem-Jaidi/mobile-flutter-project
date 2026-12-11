import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/festive_data.dart';
import '../models/advent_day.dart';
import '../models/reward.dart';
import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';

/// Écran "Calendrier de l'Avent Aura Beauty" :
/// 24 cases numérotées de 1 à 24 avec 4 états (verrouillée, disponible, ouverte, expirée),
/// compteur de progression et animation d'ouverture de boîte cadeau avec confettis.
class AdventCalendarScreen extends StatefulWidget {
  final FestiveController controller;
  final ValueChanged<String>? onUsePromoCode;

  const AdventCalendarScreen({
    super.key,
    required this.controller,
    this.onUsePromoCode,
  });

  @override
  State<AdventCalendarScreen> createState() => _AdventCalendarScreenState();
}

class _AdventCalendarScreenState extends State<AdventCalendarScreen> {
  Future<void> _handleDayTap(int day, AdventDayStatus status) async {
    switch (status) {
      case AdventDayStatus.available:
        final reward = await widget.controller.openAdventDay(day);
        if (reward != null && mounted) {
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => _GiftOpeningDialog(
              day: day,
              reward: reward,
              onUseReward: reward.hasPromoCode && widget.onUsePromoCode != null
                  ? () {
                      Navigator.pop(context); // ferme la boîte de dialogue
                      Navigator.pop(context); // revient à la boutique/panier
                      widget.onUsePromoCode!(reward.promoCode!);
                    }
                  : null,
            ),
          );
        }
      case AdventDayStatus.opened:
        final reward = widget.controller.rewardForOpenedAdventDay(day);
        if (reward != null && mounted) {
          await showDialog<void>(
            context: context,
            builder: (_) => _GiftOpeningDialog(
              day: day,
              reward: reward,
              alreadyOpened: true,
              onUseReward:
                  reward.hasPromoCode &&
                      reward.isUsableAt(widget.controller.currentDate) &&
                      widget.onUsePromoCode != null
                  ? () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      widget.onUsePromoCode!(reward.promoCode!);
                    }
                  : null,
            ),
          );
        }
      case AdventDayStatus.locked:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Patience ! La surprise du $day décembre sera bientôt disponible ✨',
              ),
            ),
          );
      case AdventDayStatus.expired:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'La case du $day décembre est malheureusement expirée.',
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier de l\'Avent')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final openedCount = widget.controller.openedAdventCount;
          final progress = openedCount / 24.0;
          final currentDay = widget.controller.currentDate.day;

          return CustomScrollView(
            slivers: [
              // En-tête luxe "24 jours, 24 surprises" + barre de progression
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AuraStyles.burgundyLuxuryGradient,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AuraColors.champagneGold.withValues(alpha: 0.55),
                    ),
                    boxShadow: AuraStyles.softCardShadow(
                      AuraColors.darkBurgundy,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AuraColors.champagneGold.withValues(
                                alpha: 0.22,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AuraColors.champagneGold.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                            child: const Text(
                              'CHRISTMAS EDITION',
                              style: TextStyle(
                                color: AuraColors.champagneGold,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.auto_awesome,
                            color: AuraColors.champagneGold,
                            size: 22,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '24 jours, 24 surprises',
                        style: TextStyle(
                          color: AuraColors.ivoryWhite,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.controller.isDemoMode
                            ? 'Mode démo actif · Date simulée : $currentDay décembre'
                            : 'Ouvrez votre boîte cadeau du jour et découvrez une attention beauté exclusive.',
                        style: TextStyle(
                          color: AuraColors.creamBeige.withValues(alpha: 0.9),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$openedCount cadeau${openedCount > 1 ? 'x' : ''} découvert${openedCount > 1 ? 's' : ''} sur 24',
                            style: const TextStyle(
                              color: AuraColors.ivoryWhite,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()} %',
                            style: const TextStyle(
                              color: AuraColors.champagneGold,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          valueColor: const AlwaysStoppedAnimation(
                            AuraColors.champagneGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Légende des 4 états
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _legendDot('Disponible', AuraColors.champagneGold),
                      _legendDot('Ouverte', AuraColors.pineGreen),
                      _legendDot('Verrouillée', AuraColors.powderRose),
                      _legendDot('Expirée', AuraColors.mutedText),
                    ],
                  ),
                ),
              ),

              // Grille des 24 boîtes cadeaux
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 120,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.88,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final config = FestiveData.adventDays[index];
                    final status = widget.controller.statusForAdventDay(
                      config.day,
                    );
                    return _AdventDayBox(
                      day: config.day,
                      status: status,
                      onTap: () => _handleDayTap(config.day, status),
                    );
                  }, childCount: FestiveData.adventDays.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AuraColors.mutedText,
          ),
        ),
      ],
    );
  }
}

/// Boîte cadeau individuelle du Calendrier de l'Avent (avec pulsation si disponible).
class _AdventDayBox extends StatefulWidget {
  final int day;
  final AdventDayStatus status;
  final VoidCallback onTap;

  const _AdventDayBox({
    required this.day,
    required this.status,
    required this.onTap,
  });

  @override
  State<_AdventDayBox> createState() => _AdventDayBoxState();
}

class _AdventDayBoxState extends State<_AdventDayBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _AdventDayBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (widget.status == AdventDayStatus.available) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Alternance élégante bordeaux / crème / rose poudré selon le numéro du jour
    final (bgColor, textColor) = switch (widget.status) {
      AdventDayStatus.available => (
        AuraColors.deepBurgundy,
        AuraColors.ivoryWhite,
      ),
      AdventDayStatus.opened => (AuraColors.pineGreen, AuraColors.ivoryWhite),
      AdventDayStatus.expired => (
        const Color(0xFFEEE8EA),
        AuraColors.mutedText,
      ),
      AdventDayStatus.locked =>
        widget.day % 3 == 0
            ? (AuraColors.creamBeige, AuraColors.deepBurgundy)
            : widget.day % 3 == 1
            ? (const Color(0xFFF6E6EA), AuraColors.deepBurgundy)
            : (Colors.white, AuraColors.deepEspresso),
    };

    final statusIcon = switch (widget.status) {
      AdventDayStatus.available => Icons.card_giftcard_rounded,
      AdventDayStatus.opened => Icons.check_circle_rounded,
      AdventDayStatus.locked => Icons.lock_outline_rounded,
      AdventDayStatus.expired => Icons.schedule_rounded,
    };

    final ribbonColor = widget.status == AdventDayStatus.expired
        ? Colors.grey.withValues(alpha: 0.25)
        : AuraColors.champagneGold.withValues(
            alpha: widget.status == AdventDayStatus.available ? 0.9 : 0.45,
          );

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulse = widget.status == AdventDayStatus.available
            ? 1.0 + 0.04 * _pulseController.value
            : 1.0;

        return Transform.scale(
          scale: pulse,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: widget.status == AdventDayStatus.available
                        ? AuraColors.champagneGold
                        : AuraColors.softBorder,
                    width: widget.status == AdventDayStatus.available ? 1.8 : 1,
                  ),
                  boxShadow: widget.status == AdventDayStatus.available
                      ? AuraStyles.goldGlowShadow(
                          0.25 + 0.25 * _pulseController.value,
                        )
                      : AuraStyles.softCardShadow(),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ruban vertical et horizontal doré
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(width: 4, color: ribbonColor),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(height: 4, color: ribbonColor),
                      ),
                    ),

                    // Badge numéro + icône au centre
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${widget.day}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Icon(
                            statusIcon,
                            size: 16,
                            color: widget.status == AdventDayStatus.available
                                ? AuraColors.champagneGold
                                : textColor.withValues(alpha: 0.8),
                          ),
                        ],
                      ),
                    ),

                    // Étoile scintillante dans le coin pour la case du jour
                    if (widget.status == AdventDayStatus.available)
                      const Positioned(
                        top: 6,
                        right: 6,
                        child: Icon(
                          Icons.auto_awesome,
                          size: 13,
                          color: AuraColors.champagneGold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Animation d'ouverture d'une boîte cadeau :
/// 1. Vibration de la boîte -> 2. Détachement du ruban -> 3. Ouverture du couvercle
/// -> 4. Explosion d'étoiles & confettis -> 5. Révélation de la récompense.
class _GiftOpeningDialog extends StatefulWidget {
  final int day;
  final Reward reward;
  final bool alreadyOpened;
  final VoidCallback? onUseReward;

  const _GiftOpeningDialog({
    required this.day,
    required this.reward,
    this.alreadyOpened = false,
    this.onUseReward,
  });

  @override
  State<_GiftOpeningDialog> createState() => _GiftOpeningDialogState();
}

class _GiftOpeningDialogState extends State<_GiftOpeningDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _openController;
  late final ConfettiController _confettiController;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 1400),
    );
    _openController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    if (widget.alreadyOpened) {
      _revealed = true;
      _openController.value = 1.0;
    } else {
      _openController.addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _revealed = true);
          _confettiController.play();
        }
      });
      _openController.forward();
    }
  }

  @override
  void dispose() {
    _openController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expiryText = DateFormat('dd/MM/yyyy').format(widget.reward.expiresAt);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _revealed
                ? _buildRewardCard(expiryText)
                : _buildAnimatedGiftBox(),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 24,
            gravity: 0.22,
            colors: const [
              AuraColors.champagneGold,
              AuraColors.deepBurgundy,
              AuraColors.powderRose,
              AuraColors.ivoryWhite,
              AuraColors.pineGreen,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedGiftBox() {
    return Container(
      key: const ValueKey('opening_box'),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AuraStyles.burgundyLuxuryGradient,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AuraColors.champagneGold),
      ),
      child: AnimatedBuilder(
        animation: _openController,
        builder: (context, _) {
          final v = _openController.value;
          // Phase 1 (0..0.4) : vibration de la boîte
          final shakeAngle = v < 0.4 ? sin(v * pi * 14) * 0.08 : 0.0;
          // Phase 2 (0.4..0.7) : détachement du ruban
          final ribbonLift = ((v - 0.38) / 0.32).clamp(0.0, 1.0);
          // Phase 3 (0.65..1.0) : ouverture du couvercle + halo lumineux
          final lidOpen = ((v - 0.62) / 0.38).clamp(0.0, 1.0);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Jour ${widget.day} · Ouverture...',
                style: const TextStyle(
                  color: AuraColors.champagneGold,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 26),
              Transform.rotate(
                angle: shakeAngle,
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Halo lumineux à l'ouverture
                      if (lidOpen > 0)
                        Container(
                          width: 90 + lidOpen * 40,
                          height: 90 + lidOpen * 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AuraColors.champagneGold.withValues(
                              alpha: 0.35 * lidOpen,
                            ),
                          ),
                        ),
                      // Base de la boîte
                      Positioned(
                        bottom: 10,
                        child: Container(
                          width: 88,
                          height: 62,
                          decoration: BoxDecoration(
                            color: AuraColors.creamBeige,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AuraColors.champagneGold),
                          ),
                        ),
                      ),
                      // Ruban qui se détache vers le haut
                      Positioned(
                        bottom: 10 + ribbonLift * 36,
                        child: Opacity(
                          opacity: (1.0 - ribbonLift * 0.85).clamp(0.0, 1.0),
                          child: Container(
                            width: 14,
                            height: 62,
                            color: AuraColors.champagneGold,
                          ),
                        ),
                      ),
                      // Couvercle qui se soulève et pivote
                      Positioned(
                        top: 26 - lidOpen * 26,
                        child: Transform.rotate(
                          angle: -lidOpen * 0.35,
                          child: Container(
                            width: 98,
                            height: 22,
                            decoration: BoxDecoration(
                              color: AuraColors.powderRose,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AuraColors.champagneGold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRewardCard(String expiryText) {
    final reward = widget.reward;
    return Container(
      key: const ValueKey('reward_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AuraColors.ivoryWhite,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AuraColors.champagneGold, width: 1.5),
        boxShadow: AuraStyles.goldGlowShadow(0.35),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: AuraStyles.burgundyLuxuryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: AuraColors.champagneGold,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'SURPRISE DU ${widget.day} DÉCEMBRE',
            style: const TextStyle(
              color: AuraColors.champagneGold,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reward.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AuraColors.deepEspresso,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AuraColors.deepBurgundy.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              reward.formattedValue,
              style: const TextStyle(
                color: AuraColors.deepBurgundy,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            reward.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: AuraColors.mutedText,
              height: 1.45,
            ),
          ),
          if (reward.hasPromoCode) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AuraColors.champagneGold),
              ),
              child: Column(
                children: [
                  const Text(
                    'CODE PROMOTIONNEL',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reward.promoCode!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6,
                      color: AuraColors.deepBurgundy,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            '${reward.conditions}\nValable jusqu\'au $expiryText',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AuraColors.mutedText,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          if (widget.onUseReward != null) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: widget.onUseReward,
                child: const Text('Utiliser ma récompense'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuer mes achats'),
            ),
          ),
        ],
      ),
    );
  }
}
