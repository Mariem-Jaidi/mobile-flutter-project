import 'package:flutter/material.dart';

import '../models/advent_day.dart';
import '../models/gift_box.dart';
import '../models/reward.dart';
import '../theme/aura_theme.dart';

/// Données configurables pour les expériences festives Aura Beauty :
/// - Les 24 surprises du Calendrier de l'Avent
/// - Les 8 segments de la roue Spin & Win et leurs poids de probabilité
/// - Les formats, emballages, rubans et messages de coffrets cadeaux
class FestiveData {
  FestiveData._();

  // ===========================================================================
  // 1. CALENDRIER DE L'AVENT — 24 SURPRISES CONFIGURABLES
  // ===========================================================================
  static const List<AdventDayConfig> adventDays = [
    AdventDayConfig(
      day: 1,
      title: 'Bienvenue dans la magie',
      description:
          'Profitez de 5 % de réduction sur toute la boutique Aura Beauty.',
      rewardType: RewardType.percentDiscount,
      value: 5,
      promoCodePrefix: 'AURA5J',
      conditions: 'Valable sur tout le catalogue, sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 2,
      title: 'Rituel Lèvres de Velours',
      description: 'Astuce pro : exfoliez doucement vos lèvres avec un peu de miel puis appliquez le Rouge à Lèvres Velours Mat au pinceau pour une tenue 12h.',
      rewardType: RewardType.beautyTip,
      value: 0,
      conditions: 'Conseil beauté exclusif signé Aura Beauty Studio.',
    ),
    AdventDayConfig(
      day: 3,
      title: 'Livraison offerte',
      description:
          'Vos frais de livraison sont offerts sur votre prochaine commande.',
      rewardType: RewardType.freeShipping,
      value: 7,
      promoCodePrefix: 'FREESHIP',
      conditions: 'Valable sur toute commande dès 40 DT.',
      minOrderAmount: 40,
    ),
    AdventDayConfig(
      day: 4,
      title: 'Douceur d\'hiver -5 DT',
      description: '5 DT offerts immédiatement sur votre panier beauté.',
      rewardType: RewardType.fixedDiscount,
      value: 5,
      promoCodePrefix: 'NOEL5DT',
      conditions: 'Valable dès 50 DT d\'achat.',
      minOrderAmount: 50,
    ),
    AdventDayConfig(
      day: 5,
      title: 'Éclat de fête -10 %',
      description: '10 % de réduction sur votre sélection maquillage.',
      rewardType: RewardType.percentDiscount,
      value: 10,
      promoCodePrefix: 'GLOW10J',
      conditions: 'Valable sur les produits et coffrets personnalisés.',
    ),
    AdventDayConfig(
      day: 6,
      title: 'Mini Gloss offert',
      description:
          'Un format voyage Gloss Cristal Repulpant offert dans votre colis.',
      rewardType: RewardType.freeProduct,
      value: 0,
      promoCodePrefix: 'GIFTGLOSS',
      conditions: 'Offert dès 90 DT d\'achat, dans la limite des stocks.',
      minOrderAmount: 90,
    ),
    AdventDayConfig(
      day: 7,
      title: 'Secret Regard Rose Gold',
      description: 'Déposez une touche de teinte champagne au coin interne de l\'œil pour illuminer instantanément votre regard lors des soirées d\'hiver.',
      rewardType: RewardType.beautyTip,
      value: 0,
      conditions: 'Conseil maquilleur exclusif Aura Beauty.',
    ),
    AdventDayConfig(
      day: 8,
      title: 'Privilège Doré -15 %',
      description: '15 % de réduction exceptionnelle sur toute votre commande.',
      rewardType: RewardType.percentDiscount,
      value: 15,
      promoCodePrefix: 'GOLD15J',
      conditions: 'Valable dès 80 DT d\'achat, hors cumul de codes.',
      minOrderAmount: 80,
    ),
    AdventDayConfig(
      day: 9,
      title: 'Livraison Express Offerte',
      description: 'Recevez vos cadeaux chez vous sans frais de livraison.',
      rewardType: RewardType.freeShipping,
      value: 7,
      promoCodePrefix: 'NOELSHIP',
      conditions: 'Valable sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 10,
      title: 'Bon Cadeau -10 DT',
      description: '10 DT de réduction sur votre commande Aura Beauty.',
      rewardType: RewardType.fixedDiscount,
      value: 10,
      promoCodePrefix: 'AURA10DT',
      conditions: 'Valable dès 100 DT d\'achat.',
      minOrderAmount: 100,
    ),
    AdventDayConfig(
      day: 11,
      title: 'Éclat Naturel -5 %',
      description: '5 % de remise immédiate sur tous vos coups de cœur.',
      rewardType: RewardType.percentDiscount,
      value: 5,
      promoCodePrefix: 'ECLAT5J',
      conditions: 'Valable sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 12,
      title: 'Mi-parcours Magique -15 %',
      description: 'Célébrez la moitié de l\'Avent avec 15 % de réduction.',
      rewardType: RewardType.percentDiscount,
      value: 15,
      promoCodePrefix: 'MAGIC15J',
      conditions: 'Valable dès 70 DT d\'achat.',
      minOrderAmount: 70,
    ),
    AdventDayConfig(
      day: 13,
      title: 'Astuce Teint Lumineux',
      description: 'Mélangez une goutte de sérum hydratant à votre Fond de Teint Éclat Soyeux pour un effet seconde peau radieux même par temps froid.',
      rewardType: RewardType.beautyTip,
      value: 0,
      conditions: 'Conseil beauté exclusif Aura Beauty.',
    ),
    AdventDayConfig(
      day: 14,
      title: 'Surprise Poudrée -5 DT',
      description: '5 DT offerts sur votre prochaine commande.',
      rewardType: RewardType.fixedDiscount,
      value: 5,
      promoCodePrefix: 'ROSE5DT',
      conditions: 'Valable dès 45 DT d\'achat.',
      minOrderAmount: 45,
    ),
    AdventDayConfig(
      day: 15,
      title: 'Soirée Prestige -10 %',
      description: '10 % de remise pour préparer vos looks de fêtes.',
      rewardType: RewardType.percentDiscount,
      value: 10,
      promoCodePrefix: 'PARTY10J',
      conditions: 'Valable sur tout le catalogue.',
    ),
    AdventDayConfig(
      day: 16,
      title: 'Pochette Velours Offerte',
      description: 'Une élégante pochette bordeaux signée Aura Beauty glissée dans votre colis.',
      rewardType: RewardType.freeProduct,
      value: 0,
      promoCodePrefix: 'VELVETBAG',
      conditions: 'Offerte dès 110 DT d\'achat.',
      minOrderAmount: 110,
    ),
    AdventDayConfig(
      day: 17,
      title: 'Livraison Offerte',
      description: 'Frais de livraison offerts pour vos achats de Noël.',
      rewardType: RewardType.freeShipping,
      value: 7,
      promoCodePrefix: 'GIFTFREE',
      conditions: 'Valable dès 35 DT d\'achat.',
      minOrderAmount: 35,
    ),
    AdventDayConfig(
      day: 18,
      title: 'Harmonie Blush Crème',
      description: 'Tapotez le Blush Crème Pêche Rosée sur le haut des pommettes et l\'arête du nez pour un effet retour de promenade hivernale.',
      rewardType: RewardType.beautyTip,
      value: 0,
      conditions: 'Conseil maquillage exclusif Aura Beauty.',
    ),
    AdventDayConfig(
      day: 19,
      title: 'Offre Étoile -10 DT',
      description: '10 DT offerts sur vos cadeaux beauté.',
      rewardType: RewardType.fixedDiscount,
      value: 10,
      promoCodePrefix: 'STAR10DT',
      conditions: 'Valable dès 90 DT d\'achat.',
      minOrderAmount: 90,
    ),
    AdventDayConfig(
      day: 20,
      title: 'Compte à Rebours -15 %',
      description: '15 % de réduction à quatre jours du réveillon.',
      rewardType: RewardType.percentDiscount,
      value: 15,
      promoCodePrefix: 'XMAS15J',
      conditions: 'Valable dès 60 DT d\'achat.',
      minOrderAmount: 60,
    ),
    AdventDayConfig(
      day: 21,
      title: 'Douceur Dorée -10 %',
      description: '10 % de remise immédiate sur tout votre panier.',
      rewardType: RewardType.percentDiscount,
      value: 10,
      promoCodePrefix: 'DORE10J',
      conditions: 'Valable sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 22,
      title: 'Livraison VIP Offerte',
      description: 'Livraison 24h entièrement offerte pour vos cadeaux de dernière minute.',
      rewardType: RewardType.freeShipping,
      value: 7,
      promoCodePrefix: 'VIPSHIP',
      conditions: 'Valable sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 23,
      title: 'Veille de Fête -15 %',
      description: '15 % de réduction pour sublimer votre réveillon.',
      rewardType: RewardType.percentDiscount,
      value: 15,
      promoCodePrefix: 'EVE15J',
      conditions: 'Valable sans minimum d\'achat.',
    ),
    AdventDayConfig(
      day: 24,
      title: 'Grand Cadeau de Noël -20 %',
      description: 'Notre plus belle surprise : 20 % de réduction exceptionnelle sur toute la boutique Aura Beauty !',
      rewardType: RewardType.percentDiscount,
      value: 20,
      promoCodePrefix: 'NOEL20J',
      conditions:
          'Valable sur tout le catalogue et les coffrets personnalisés.',
    ),
  ];

  // ===========================================================================
  // 2. SPIN & WIN — 8 SEGMENTS CONFIGURABLES AVEC PROBABILITÉS
  // ===========================================================================
  static const List<SpinSegmentConfig> spinSegments = [
    SpinSegmentConfig(
      id: 'pct_5',
      shortLabel: '-5 %',
      title: '5 % de réduction',
      description:
          'Profitez de 5 % offerts sur votre prochaine commande Aura Beauty.',
      rewardType: RewardType.percentDiscount,
      value: 5,
      promoCodePrefix: 'SPIN5-',
      conditions: 'Valable 14 jours, sans minimum d\'achat.',
      weight: 22,
    ),
    SpinSegmentConfig(
      id: 'pct_10',
      shortLabel: '-10 %',
      title: '10 % de réduction',
      description:
          '10 % de remise sur toute la sélection maquillage et coffrets.',
      rewardType: RewardType.percentDiscount,
      value: 10,
      promoCodePrefix: 'SPIN10-',
      conditions: 'Valable 14 jours dès 40 DT d\'achat.',
      minOrderAmount: 40,
      weight: 16,
    ),
    SpinSegmentConfig(
      id: 'fixed_5',
      shortLabel: '-5 DT',
      title: '5 DT de réduction',
      description: '5 DT déduits immédiatement de votre panier.',
      rewardType: RewardType.fixedDiscount,
      value: 5,
      promoCodePrefix: 'WIN5DT-',
      conditions: 'Valable 14 jours dès 50 DT d\'achat.',
      minOrderAmount: 50,
      weight: 16,
    ),
    SpinSegmentConfig(
      id: 'free_ship',
      shortLabel: 'Livraison\nofferte',
      title: 'Livraison gratuite',
      description:
          'Vos frais de livraison (7.00 DT) sont offerts sur votre commande.',
      rewardType: RewardType.freeShipping,
      value: 7,
      promoCodePrefix: 'SHIPFREE-',
      conditions: 'Valable 14 jours sans minimum d\'achat.',
      weight: 15,
    ),
    SpinSegmentConfig(
      id: 'pct_15',
      shortLabel: '-15 %',
      title: '15 % de réduction',
      description: '15 % de remise sur tout le catalogue Aura Beauty.',
      rewardType: RewardType.percentDiscount,
      value: 15,
      promoCodePrefix: 'SPIN15-',
      conditions: 'Valable 14 jours dès 70 DT d\'achat.',
      minOrderAmount: 70,
      weight: 10,
    ),
    SpinSegmentConfig(
      id: 'fixed_10',
      shortLabel: '-10 DT',
      title: '10 DT de réduction',
      description: '10 DT offerts sur vos essentiels maquillage préférés.',
      rewardType: RewardType.fixedDiscount,
      value: 10,
      promoCodePrefix: 'WIN10DT-',
      conditions: 'Valable 14 jours dès 90 DT d\'achat.',
      minOrderAmount: 90,
      weight: 8,
    ),
    SpinSegmentConfig(
      id: 'beauty_tip',
      shortLabel: 'Conseil\nVIP',
      title: 'Conseil beauté exclusif',
      description: 'Astuce Glow Aura : appliquez votre illuminateur sur peau légèrement hydratée avant de fixer avec une brume fine pour un éclat satiné longue durée.',
      rewardType: RewardType.beautyTip,
      value: 0,
      conditions: 'Conseil beauté signé par nos makeup artists.',
      weight: 9,
    ),
    SpinSegmentConfig(
      id: 'pct_20',
      shortLabel: '-20 %',
      title: 'Jackpot 20 % !',
      description:
          'Félicitations ! Vous remportez 20 % de réduction exceptionnelle.',
      rewardType: RewardType.percentDiscount,
      value: 20,
      promoCodePrefix: 'JACKPOT20-',
      conditions: 'Valable 14 jours dès 80 DT d\'achat.',
      minOrderAmount: 80,
      weight: 4,
    ),
  ];

  // ===========================================================================
  // 3. COFFRETS CADEAUX PERSONNALISÉS — FORMATS, EMBALLAGES & RUBANS
  // ===========================================================================
  static const List<GiftBoxSize> giftBoxSizes = [
    GiftBoxSize(
      id: 'mini',
      name: 'Mini Beauty Box',
      tagline: 'L\'attention délicate',
      description: 'Un écrin raffiné idéal pour composer un duo ou trio maquillage chic.',
      minProducts: 2,
      maxProducts: 3,
      packagingPrice: 8.00,
      bundleDiscountPercent: 0,
      accentColor: AuraColors.powderRose,
      icon: Icons.card_giftcard_rounded,
    ),
    GiftBoxSize(
      id: 'glam',
      name: 'Glam Beauty Box',
      tagline: 'Le choix signature · -5 %',
      description: 'Notre coffret moyen format habillé de papier de soie champagne, avec 5 % offerts sur les produits.',
      minProducts: 4,
      maxProducts: 5,
      packagingPrice: 12.00,
      bundleDiscountPercent: 5,
      accentColor: AuraColors.deepBurgundy,
      icon: Icons.auto_awesome_rounded,
    ),
    GiftBoxSize(
      id: 'luxury',
      name: 'Luxury Beauty Box',
      tagline: 'L\'écrin d\'exception · -10 %',
      description: 'Grand coffret rigide haute couture avec finitions dorées à chaud et 10 % offerts sur votre sélection.',
      minProducts: 6,
      maxProducts: 8,
      packagingPrice: 18.00,
      bundleDiscountPercent: 10,
      accentColor: AuraColors.champagneGold,
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  static const List<GiftBoxPackaging> giftBoxPackagings = [
    GiftBoxPackaging(
      id: 'burgundy_gold',
      name: 'Bordeaux & Doré',
      subtitle: 'Velours profond et dorure champagne',
      primaryColor: AuraColors.darkBurgundy,
      secondaryColor: AuraColors.deepBurgundy,
      accentColor: AuraColors.champagneGold,
    ),
    GiftBoxPackaging(
      id: 'powder_rose',
      name: 'Rose Poudré',
      subtitle: 'Douceur romantique et satinée',
      primaryColor: Color(0xFFD8A7B1),
      secondaryColor: Color(0xFFEBC8CF),
      accentColor: AuraColors.deepBurgundy,
    ),
    GiftBoxPackaging(
      id: 'ivory_champagne',
      name: 'Blanc & Champagne',
      subtitle: 'Minimalisme lumineux et chic',
      primaryColor: AuraColors.creamBeige,
      secondaryColor: AuraColors.ivoryWhite,
      accentColor: AuraColors.champagneGold,
    ),
    GiftBoxPackaging(
      id: 'christmas_edition',
      name: 'Christmas Edition',
      subtitle: 'Écrin festif sapin, dorures & flocons',
      primaryColor: AuraColors.pineGreen,
      secondaryColor: AuraColors.darkBurgundy,
      accentColor: AuraColors.champagneGold,
      christmasOnly: true,
    ),
  ];

  static const List<GiftBoxRibbon> giftBoxRibbons = [
    GiftBoxRibbon(
      id: 'gold',
      name: 'Doré champagne',
      color: AuraColors.champagneGold,
    ),
    GiftBoxRibbon(
      id: 'burgundy',
      name: 'Bordeaux',
      color: AuraColors.deepBurgundy,
    ),
    GiftBoxRibbon(
      id: 'rose',
      name: 'Rose poudré',
      color: AuraColors.powderRose,
    ),
    GiftBoxRibbon(
      id: 'ivory',
      name: 'Ivoire satiné',
      color: AuraColors.ivoryWhite,
    ),
    GiftBoxRibbon(id: 'pine', name: 'Vert sapin', color: AuraColors.pineGreen),
  ];

  static const List<String> giftMessagePresets = [
    'Joyeux Noël, avec amour !',
    'Pour une personne exceptionnelle',
    'Happy Birthday',
    'Un petit cadeau pour toi',
  ];
}
