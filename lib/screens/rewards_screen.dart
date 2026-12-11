import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/reward.dart';
import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';

/// Espace centralisé "Mes récompenses" regroupant tous les cadeaux obtenus
/// via le Calendrier de l'Avent et Spin & Win.
class RewardsScreen extends StatelessWidget {
  final FestiveController controller;
  final ValueChanged<String>? onUsePromoCode;

  const RewardsScreen({
    super.key,
    required this.controller,
    this.onUsePromoCode,
  });

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Mes récompenses')),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final rewards = controller.rewards;
          final now = controller.currentDate;

          if (rewards.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            itemCount: rewards.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final reward = rewards[index];
              final status = reward.effectiveStatus(now);
              return _RewardCard(
                reward: reward,
                status: status,
                formattedExpiry: dateFmt.format(reward.expiresAt),
                onUseCode:
                    (reward.hasPromoCode &&
                        status == RewardStatus.available &&
                        onUsePromoCode != null)
                    ? () {
                        onUsePromoCode!(reward.promoCode!);
                        Navigator.pop(context);
                      }
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                size: 46,
                color: AuraColors.deepBurgundy,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Aucune récompense pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AuraColors.deepEspresso,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ouvrez une case du Calendrier de l\'Avent ou tournez la roue Spin & Win pour gagner des surprises exclusives.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: AuraColors.mutedText,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  final Reward reward;
  final RewardStatus status;
  final String formattedExpiry;
  final VoidCallback? onUseCode;

  const _RewardCard({
    required this.reward,
    required this.status,
    required this.formattedExpiry,
    this.onUseCode,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = status == RewardStatus.available;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isAvailable
              ? AuraColors.champagneGold.withValues(alpha: 0.7)
              : AuraColors.softBorder,
        ),
        boxShadow: isAvailable ? AuraStyles.softCardShadow() : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête : valeur + statut + origine
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: isAvailable
                      ? AuraStyles.burgundyLuxuryGradient
                      : null,
                  color: isAvailable ? null : AuraColors.creamBeige,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reward.formattedValue,
                  style: TextStyle(
                    color: isAvailable
                        ? AuraColors.ivoryWhite
                        : AuraColors.mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _statusPill(status),
              const Spacer(),
              Text(
                reward.sourceLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AuraColors.mutedText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            reward.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AuraColors.deepEspresso,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            reward.description,
            style: const TextStyle(
              fontSize: 13.5,
              color: AuraColors.mutedText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Code promo + bouton copier
          if (reward.hasPromoCode) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                    color: AuraColors.deepBurgundy,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reward.promoCode!,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: reward.promoCode!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Code ${reward.promoCode} copié'),
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Conditions et expiration
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AuraColors.mutedText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${reward.conditions} · Expire le $formattedExpiry',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AuraColors.mutedText,
                  ),
                ),
              ),
            ],
          ),

          if (onUseCode != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onUseCode,
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text('Utiliser ma récompense'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusPill(RewardStatus status) {
    final (label, bg, fg) = switch (status) {
      RewardStatus.available => (
        'Disponible',
        const Color(0xFFE6F4EC),
        AuraColors.successGreen,
      ),
      RewardStatus.used => (
        'Utilisée',
        AuraColors.creamBeige,
        AuraColors.mutedText,
      ),
      RewardStatus.expired => (
        'Expirée',
        const Color(0xFFFCE8E8),
        AuraColors.errorRed,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
