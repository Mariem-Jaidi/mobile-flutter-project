import 'reward.dart';

/// Les 4 états possibles d'une case du Calendrier de l'Avent.
enum AdventDayStatus {
  locked, // Le jour n'est pas encore arrivé
  available, // Le cadeau du jour peut être ouvert
  opened, // La surprise a déjà été découverte
  expired, // Le jour est passé sans avoir été ouvert
}

/// Configuration d'une case du Calendrier de l'Avent (jour 1 à 24).
class AdventDayConfig {
  final int day;
  final String title;
  final String description;
  final RewardType rewardType;
  final double value;
  final String? promoCodePrefix;
  final String conditions;
  final double minOrderAmount;
  final int validDays;

  const AdventDayConfig({
    required this.day,
    required this.title,
    required this.description,
    required this.rewardType,
    required this.value,
    this.promoCodePrefix,
    required this.conditions,
    this.minOrderAmount = 0,
    this.validDays = 20,
  });

  /// Crée une instance de [Reward] datée pour l'année et le jour donnés.
  Reward buildReward(DateTime obtainedAt) {
    final code = promoCodePrefix != null
        ? '$promoCodePrefix${day.toString().padLeft(2, '0')}'
        : null;
    return Reward(
      id: 'advent_${obtainedAt.year}_day_$day',
      title: title,
      description: description,
      promoCode: code,
      type: rewardType,
      value: value,
      obtainedAt: obtainedAt,
      expiresAt: obtainedAt.add(Duration(days: validDays)),
      conditions: conditions,
      minOrderAmount: minOrderAmount,
      source: RewardSource.adventCalendar,
    );
  }
}

/// Configuration d'un segment de la roue Spin & Win.
class SpinSegmentConfig {
  final String id;
  final String shortLabel;
  final String title;
  final String description;
  final RewardType rewardType;
  final double value;
  final String? promoCodePrefix;
  final String conditions;
  final double minOrderAmount;
  final double weight; // Poids relatif pour calculer la probabilité

  const SpinSegmentConfig({
    required this.id,
    required this.shortLabel,
    required this.title,
    required this.description,
    required this.rewardType,
    required this.value,
    this.promoCodePrefix,
    required this.conditions,
    this.minOrderAmount = 0,
    required this.weight,
  });

  /// Construit une récompense unique datée lors d'un gain sur la roue.
  Reward buildReward(DateTime obtainedAt) {
    final stamp =
        '${obtainedAt.month.toString().padLeft(2, '0')}${obtainedAt.day.toString().padLeft(2, '0')}';
    final code = promoCodePrefix != null ? '$promoCodePrefix$stamp' : null;
    return Reward(
      id: 'spin_${obtainedAt.millisecondsSinceEpoch}_$id',
      title: title,
      description: description,
      promoCode: code,
      type: rewardType,
      value: value,
      obtainedAt: obtainedAt,
      expiresAt: obtainedAt.add(const Duration(days: 14)),
      conditions: conditions,
      minOrderAmount: minOrderAmount,
      source: RewardSource.spinAndWin,
    );
  }
}
