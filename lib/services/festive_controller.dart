import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/festive_data.dart';
import '../models/advent_day.dart';
import '../models/reward.dart';

/// Résultat de la validation d'un code promotionnel dans le panier.
class PromoValidationResult {
  final bool isValid;
  final String message;
  final Reward? reward;

  const PromoValidationResult({
    required this.isValid,
    required this.message,
    this.reward,
  });
}

/// Contrôleur central des fonctionnalités festives, des récompenses,
/// des préférences locales et du mode démonstration.
///
/// NOTE DE SÉCURITÉ :
/// Ce projet n'ayant pas de backend, la persistance utilise [SharedPreferences]
/// à des fins de démonstration locale. En production commerciale, les tirages,
/// quotas quotidiens, prix, stocks et codes promotionnels doivent impérativement
/// être validés côté serveur.
class FestiveController extends ChangeNotifier {
  // Clés de persistance locale
  static const _keySoundEnabled = 'aura_christmas_sound_enabled';
  static const _keyIntroSeenYear = 'aura_christmas_intro_seen_year';
  static const _keyAdventYear = 'aura_advent_year';
  static const _keyAdventOpenedDays = 'aura_advent_opened_days';
  static const _keyLastSpinDate = 'aura_spin_last_date';
  static const _keyLastSpinRewardId = 'aura_spin_last_reward_id';
  static const _keyRewardsJson = 'aura_rewards_list';
  static const _keyDemoMode = 'aura_demo_mode';
  static const _keyDemoChristmasForced = 'aura_demo_christmas_forced';
  static const _keyDemoSimDay = 'aura_demo_simulated_day';

  final DateTime Function() _clock;
  final Random _random;

  SharedPreferences? _prefs;
  bool _initialized = false;

  // Préférences & animation d'ouverture
  bool _isSoundEnabled = true;
  int? _introSeenYear;

  // Mode démonstration (désactivé par défaut hors utilisation explicite)
  bool _isDemoMode = false;
  bool _forceChristmasSeason = false;
  int? _simulatedDecemberDay;

  // Calendrier de l'Avent
  int _adventYear = DateTime.now().year;
  final Set<int> _openedAdventDays = {};

  // Spin & Win
  String? _lastSpinDateKey; // format YYYY-MM-DD
  String? _lastSpinRewardId;

  // Récompenses & code promo appliqué au panier
  final List<Reward> _rewards = [];
  String? _appliedRewardId;

  FestiveController({DateTime Function()? clock, Random? random})
    : _clock = clock ?? DateTime.now,
      _random = random ?? Random();

  // ===========================================================================
  // INITIALISATION & PERSISTANCE
  // ===========================================================================

  bool get isInitialized => _initialized;

  /// Charge les préférences et récompenses sauvegardées.
  /// Retourne `true` si la persistance a pu être chargée correctement.
  Future<bool> init() async {
    if (_initialized) return true;
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadFromPrefs(_prefs!);
      _syncAdventYearIfNeeded();
      _initialized = true;
      notifyListeners();
      return true;
    } catch (_) {
      // En cas d'environnement sans plugin SharedPreferences, l'app reste fonctionnelle.
      _initialized = true;
      return false;
    }
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    _isSoundEnabled = prefs.getBool(_keySoundEnabled) ?? true;
    _introSeenYear = prefs.getInt(_keyIntroSeenYear);

    _isDemoMode = prefs.getBool(_keyDemoMode) ?? false;
    _forceChristmasSeason = prefs.getBool(_keyDemoChristmasForced) ?? false;
    _simulatedDecemberDay = prefs.getInt(_keyDemoSimDay);

    _adventYear = prefs.getInt(_keyAdventYear) ?? currentDate.year;
    final openedStrings = prefs.getStringList(_keyAdventOpenedDays) ?? [];
    _openedAdventDays
      ..clear()
      ..addAll(openedStrings.map(int.tryParse).whereType<int>());

    _lastSpinDateKey = prefs.getString(_keyLastSpinDate);
    _lastSpinRewardId = prefs.getString(_keyLastSpinRewardId);

    final rawRewards = prefs.getString(_keyRewardsJson);
    _rewards.clear();
    if (rawRewards != null && rawRewards.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawRewards) as List<dynamic>;
        for (final entry in decoded) {
          _rewards.add(Reward.fromJson(entry as Map<String, dynamic>));
        }
      } catch (_) {}
    }
  }

  Future<void> _saveRewards() async {
    final encoded = jsonEncode(_rewards.map((r) => r.toJson()).toList());
    await _prefs?.setString(_keyRewardsJson, encoded);
  }

  /// Renouvelle automatiquement le Calendrier de l'Avent au changement d'année.
  void _syncAdventYearIfNeeded() {
    final year = currentDate.year;
    if (_adventYear != year) {
      _adventYear = year;
      _openedAdventDays.clear();
      _prefs?.setInt(_keyAdventYear, _adventYear);
      _prefs?.setStringList(_keyAdventOpenedDays, []);
    }
  }

  // ===========================================================================
  // DATE & PÉRIODE FESTIVE (1er AU 31 DÉCEMBRE + MODE DÉMO)
  // ===========================================================================

  /// Date effective utilisée par la boutique (réelle ou simulée en mode démo).
  DateTime get currentDate {
    final realNow = _clock();
    if (_isDemoMode && _simulatedDecemberDay != null) {
      return DateTime(
        realNow.year,
        12,
        _simulatedDecemberDay!.clamp(1, 31),
        realNow.hour,
        realNow.minute,
        realNow.second,
      );
    }
    return realNow;
  }

  /// Vrai du 1er au 31 décembre, ou si le mode démo force le thème Christmas.
  bool get isChristmasSeason {
    if (_isDemoMode &&
        (_forceChristmasSeason || _simulatedDecemberDay != null)) {
      return true;
    }
    return currentDate.month == DateTime.december;
  }

  bool get isSoundEnabled => _isSoundEnabled;
  bool get isDemoMode => _isDemoMode;
  bool get forceChristmasSeason => _forceChristmasSeason;
  int? get simulatedDecemberDay => _simulatedDecemberDay;

  /// Vrai si l'animation Christmas doit se lancer automatiquement au démarrage.
  bool get shouldAutoShowIntro =>
      isChristmasSeason && _introSeenYear != currentDate.year;

  Future<void> markIntroAsSeen() async {
    _introSeenYear = currentDate.year;
    await _prefs?.setInt(_keyIntroSeenYear, _introSeenYear!);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _isSoundEnabled = enabled;
    await _prefs?.setBool(_keySoundEnabled, enabled);
    notifyListeners();
  }

  // ===========================================================================
  // CALENDRIER DE L'AVENT (24 CASES, 4 ÉTATS, PERSISTANCE ANNUELLE)
  // ===========================================================================

  Set<int> get openedAdventDays => Set.unmodifiable(_openedAdventDays);
  int get openedAdventCount => _openedAdventDays.length;

  /// Calcule l'état d'une case du calendrier (1 à 24).
  AdventDayStatus statusForAdventDay(int day) {
    _syncAdventYearIfNeeded();
    if (_openedAdventDays.contains(day)) {
      return AdventDayStatus.opened;
    }

    final now = currentDate;
    if (now.month < DateTime.december) {
      return AdventDayStatus.locked;
    }

    if (day == now.day) {
      return AdventDayStatus.available;
    }
    if (day < now.day) {
      return AdventDayStatus.expired;
    }
    return AdventDayStatus.locked;
  }

  /// Ouvre une case disponible du Calendrier de l'Avent et enregistre sa récompense.
  /// Retourne `null` si la case n'est pas ouvrable (verrouillée, expirée ou déjà ouverte).
  Future<Reward?> openAdventDay(int day) async {
    if (statusForAdventDay(day) != AdventDayStatus.available) {
      return null;
    }

    final config = FestiveData.adventDays.firstWhere((c) => c.day == day);
    final reward = config.buildReward(currentDate);

    _openedAdventDays.add(day);
    _rewards.insert(0, reward);

    await _prefs?.setInt(_keyAdventYear, _adventYear);
    await _prefs?.setStringList(
      _keyAdventOpenedDays,
      _openedAdventDays.map((d) => d.toString()).toList(),
    );
    await _saveRewards();
    notifyListeners();
    return reward;
  }

  /// Retrouve la récompense déjà obtenue pour un jour ouvert du calendrier.
  Reward? rewardForOpenedAdventDay(int day) {
    final expectedId = 'advent_${currentDate.year}_day_$day';
    for (final reward in _rewards) {
      if (reward.id == expectedId) return reward;
    }
    return null;
  }

  // ===========================================================================
  // SPIN & WIN (1 PARTICIPATION GRATUITE / JOUR, TIRAGE PONDÉRÉ)
  // ===========================================================================

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  /// Vrai si l'utilisateur peut tourner la roue aujourd'hui.
  bool get canSpinToday => _lastSpinDateKey != _dateKey(currentDate);

  /// Durée restante avant minuit (prochaine participation gratuite).
  Duration get timeUntilNextSpin {
    final now = currentDate;
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final diff = tomorrow.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Dernière récompense remportée sur la roue.
  Reward? get lastSpinReward {
    if (_lastSpinRewardId == null) return null;
    for (final reward in _rewards) {
      if (reward.id == _lastSpinRewardId) return reward;
    }
    return null;
  }

  /// Calcule la probabilité en pourcentage (0-100) d'un segment de la roue.
  double probabilityPercentForSegment(SpinSegmentConfig segment) {
    final totalWeight = FestiveData.spinSegments.fold<double>(
      0,
      (sum, s) => sum + s.weight,
    );
    if (totalWeight <= 0) return 0;
    return (segment.weight / totalWeight) * 100.0;
  }

  /// Détermine l'index gagnant AVANT l'animation pour garantir la cohérence
  /// parfaite entre la récompense obtenue et le segment affiché sous la flèche.
  int pickWeightedSegmentIndex() {
    final segments = FestiveData.spinSegments;
    final totalWeight = segments.fold<double>(0, (sum, s) => sum + s.weight);
    double roll = _random.nextDouble() * totalWeight;

    for (var i = 0; i < segments.length; i++) {
      roll -= segments[i].weight;
      if (roll <= 0) return i;
    }
    return segments.length - 1;
  }

  /// Enregistre le résultat du tirage Spin & Win et verrouille la journée.
  Future<Reward> recordSpinWin(int segmentIndex) async {
    final segment = FestiveData.spinSegments[segmentIndex];
    final now = currentDate;
    final reward = segment.buildReward(now);

    _lastSpinDateKey = _dateKey(now);
    _lastSpinRewardId = reward.id;
    _rewards.insert(0, reward);

    await _prefs?.setString(_keyLastSpinDate, _lastSpinDateKey!);
    await _prefs?.setString(_keyLastSpinRewardId, _lastSpinRewardId!);
    await _saveRewards();
    notifyListeners();
    return reward;
  }

  // ===========================================================================
  // SYSTÈME CENTRALISÉ DE RÉCOMPENSES & CODES PROMOTIONNELS
  // ===========================================================================

  List<Reward> get rewards => List.unmodifiable(_rewards);

  List<Reward> get usablePromoRewards {
    final now = currentDate;
    return _rewards.where((r) => r.isUsableAt(now)).toList();
  }

  int get availableRewardsCount {
    final now = currentDate;
    return _rewards
        .where((r) => r.effectiveStatus(now) == RewardStatus.available)
        .length;
  }

  /// Récompense actuellement appliquée au panier (un seul code promo à la fois).
  Reward? get appliedReward {
    if (_appliedRewardId == null) return null;
    final now = currentDate;
    for (final reward in _rewards) {
      if (reward.id == _appliedRewardId && reward.isUsableAt(now)) {
        return reward;
      }
    }
    return null;
  }

  /// Valide et applique un code promotionnel saisi dans le panier.
  PromoValidationResult applyPromoCode(String rawCode, double cartSubtotal) {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      return const PromoValidationResult(
        isValid: false,
        message: 'Veuillez saisir un code promotionnel.',
      );
    }

    final now = currentDate;
    Reward? match;
    for (final reward in _rewards) {
      if (reward.promoCode?.toUpperCase() == normalized) {
        match = reward;
        break;
      }
    }

    if (match == null) {
      return const PromoValidationResult(
        isValid: false,
        message: 'Code promotionnel introuvable ou invalide.',
      );
    }

    final status = match.effectiveStatus(now);
    if (status == RewardStatus.used) {
      return const PromoValidationResult(
        isValid: false,
        message: 'Ce code promotionnel a déjà été utilisé.',
      );
    }
    if (status == RewardStatus.expired) {
      return const PromoValidationResult(
        isValid: false,
        message: 'Ce code promotionnel est expiré.',
      );
    }
    if (cartSubtotal < match.minOrderAmount) {
      return PromoValidationResult(
        isValid: false,
        message:
            'Commande minimum requise : ${match.minOrderAmount.toStringAsFixed(0)} DT.',
      );
    }

    _appliedRewardId = match.id;
    notifyListeners();
    return PromoValidationResult(
      isValid: true,
      message: 'Code ${match.promoCode} appliqué : ${match.formattedValue}',
      reward: match,
    );
  }

  /// Retire le code promotionnel appliqué au panier sans le consommer.
  void removeAppliedPromoCode() {
    if (_appliedRewardId == null) return;
    _appliedRewardId = null;
    notifyListeners();
  }

  /// Consomme définitivement la récompense appliquée UNIQUEMENT après confirmation de commande.
  Future<void> consumeAppliedRewardOnCheckout() async {
    final active = appliedReward;
    if (active == null) return;

    final idx = _rewards.indexWhere((r) => r.id == active.id);
    if (idx != -1) {
      _rewards[idx] = _rewards[idx].copyWith(status: RewardStatus.used);
    }
    _appliedRewardId = null;
    await _saveRewards();
    notifyListeners();
  }

  // ===========================================================================
  // MODE DÉMONSTRATION (POUR PRÉSENTATION & TESTS)
  // ===========================================================================

  Future<void> setDemoMode(bool enabled) async {
    _isDemoMode = enabled;
    if (!enabled) {
      _forceChristmasSeason = false;
      _simulatedDecemberDay = null;
      await _prefs?.remove(_keyDemoSimDay);
    }
    await _prefs?.setBool(_keyDemoMode, _isDemoMode);
    await _prefs?.setBool(_keyDemoChristmasForced, _forceChristmasSeason);
    notifyListeners();
  }

  Future<void> setForceChristmasSeason(bool forced) async {
    _isDemoMode = true;
    _forceChristmasSeason = forced;
    await _prefs?.setBool(_keyDemoMode, true);
    await _prefs?.setBool(_keyDemoChristmasForced, forced);
    notifyListeners();
  }

  Future<void> setSimulatedDecemberDay(int? day) async {
    _isDemoMode = true;
    _simulatedDecemberDay = day?.clamp(1, 24);
    await _prefs?.setBool(_keyDemoMode, true);
    if (_simulatedDecemberDay == null) {
      await _prefs?.remove(_keyDemoSimDay);
    } else {
      await _prefs?.setInt(_keyDemoSimDay, _simulatedDecemberDay!);
    }
    notifyListeners();
  }

  /// Réinitialise le drapeau "intro déjà vue" pour tester l'ouverture auto.
  Future<void> resetIntroSeenForDemo() async {
    _introSeenYear = null;
    await _prefs?.remove(_keyIntroSeenYear);
    notifyListeners();
  }

  /// Réinitialise la participation quotidienne de Spin & Win en mode démo.
  Future<void> resetSpinForDemo() async {
    _lastSpinDateKey = null;
    await _prefs?.remove(_keyLastSpinDate);
    notifyListeners();
  }

  /// Réinitialise les cases ouvertes du Calendrier de l'Avent en mode démo.
  Future<void> resetAdventCalendarForDemo() async {
    _openedAdventDays.clear();
    await _prefs?.setStringList(_keyAdventOpenedDays, []);
    notifyListeners();
  }

  /// Ajoute un code promo de démonstration prêt à être testé dans le panier.
  Future<Reward> addSampleDemoReward() async {
    final now = currentDate;
    final sample = Reward(
      id: 'demo_${now.millisecondsSinceEpoch}',
      title: 'Offre Découverte Noël -15 %',
      description: 'Code de démonstration pour tester la réduction panier.',
      promoCode: 'AURA15',
      type: RewardType.percentDiscount,
      value: 15,
      obtainedAt: now,
      expiresAt: now.add(const Duration(days: 30)),
      conditions: 'Code de démonstration valable sans minimum d\'achat.',
      source: RewardSource.adventCalendar,
    );
    _rewards.removeWhere((r) => r.promoCode == 'AURA15');
    _rewards.insert(0, sample);
    await _saveRewards();
    notifyListeners();
    return sample;
  }
}
