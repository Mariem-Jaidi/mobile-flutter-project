/// Type de récompense promotionnelle ou éditoriale.
enum RewardType {
  percentDiscount,
  fixedDiscount,
  freeShipping,
  freeProduct,
  beautyTip,
}

/// Origine de la récompense dans l'application.
enum RewardSource { adventCalendar, spinAndWin }

/// Statut courant d'une récompense utilisateur.
enum RewardStatus { available, used, expired }

/// Modèle centralisé d'une récompense (Calendrier de l'Avent ou Spin & Win).
class Reward {
  final String id;
  final String title;
  final String description;
  final String? promoCode;
  final RewardType type;
  final double value; // pourcentage (ex: 10) ou montant en DT (ex: 5)
  final DateTime obtainedAt;
  final DateTime expiresAt;
  final String conditions;
  final double minOrderAmount;
  final RewardSource source;
  final RewardStatus status;

  const Reward({
    required this.id,
    required this.title,
    required this.description,
    this.promoCode,
    required this.type,
    required this.value,
    required this.obtainedAt,
    required this.expiresAt,
    required this.conditions,
    this.minOrderAmount = 0,
    required this.source,
    this.status = RewardStatus.available,
  });

  /// Vrai si cette récompense possède un code applicable au panier.
  bool get hasPromoCode => promoCode != null && promoCode!.trim().isNotEmpty;

  /// Calcule le statut effectif en tenant compte de la date de référence.
  RewardStatus effectiveStatus(DateTime now) {
    if (status == RewardStatus.used) return RewardStatus.used;
    if (now.isAfter(expiresAt)) return RewardStatus.expired;
    return RewardStatus.available;
  }

  /// Vrai si le code peut être appliqué au panier à l'instant [now].
  bool isUsableAt(DateTime now) =>
      hasPromoCode && effectiveStatus(now) == RewardStatus.available;

  /// Libellé lisible de la valeur de la récompense.
  String get formattedValue {
    switch (type) {
      case RewardType.percentDiscount:
        return '-${value.toStringAsFixed(0)} %';
      case RewardType.fixedDiscount:
        return '-${value.toStringAsFixed(0)} DT';
      case RewardType.freeShipping:
        return 'Livraison offerte';
      case RewardType.freeProduct:
        return 'Cadeau offert';
      case RewardType.beautyTip:
        return 'Conseil VIP';
    }
  }

  /// Libellé de la source en français.
  String get sourceLabel {
    switch (source) {
      case RewardSource.adventCalendar:
        return 'Calendrier de l\'Avent';
      case RewardSource.spinAndWin:
        return 'Spin & Win';
    }
  }

  /// Calcule la réduction monétaire (hors frais de port) pour un sous-total donné.
  double computeDiscount(double subtotal) {
    if (subtotal < minOrderAmount) return 0;
    switch (type) {
      case RewardType.percentDiscount:
        return (subtotal * (value / 100.0)).clamp(0.0, subtotal);
      case RewardType.fixedDiscount:
        return value.clamp(0.0, subtotal);
      case RewardType.freeShipping:
      case RewardType.freeProduct:
      case RewardType.beautyTip:
        return 0;
    }
  }

  /// Vrai si la récompense offre les frais de livraison pour ce sous-total.
  bool grantsFreeShipping(double subtotal) {
    return type == RewardType.freeShipping && subtotal >= minOrderAmount;
  }

  Reward copyWith({RewardStatus? status}) {
    return Reward(
      id: id,
      title: title,
      description: description,
      promoCode: promoCode,
      type: type,
      value: value,
      obtainedAt: obtainedAt,
      expiresAt: expiresAt,
      conditions: conditions,
      minOrderAmount: minOrderAmount,
      source: source,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'promoCode': promoCode,
    'type': type.name,
    'value': value,
    'obtainedAt': obtainedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'conditions': conditions,
    'minOrderAmount': minOrderAmount,
    'source': source.name,
    'status': status.name,
  };

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      promoCode: json['promoCode'] as String?,
      type: RewardType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => RewardType.beautyTip,
      ),
      value: (json['value'] as num).toDouble(),
      obtainedAt: DateTime.parse(json['obtainedAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      conditions: json['conditions'] as String,
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0,
      source: RewardSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => RewardSource.adventCalendar,
      ),
      status: RewardStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RewardStatus.available,
      ),
    );
  }
}
