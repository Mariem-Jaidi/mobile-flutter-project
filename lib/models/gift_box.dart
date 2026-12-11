import 'package:flutter/material.dart';

import 'product.dart';

/// Taille configurable d'un coffret cadeau personnalisé.
class GiftBoxSize {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final int minProducts;
  final int maxProducts;
  final double packagingPrice;
  final double bundleDiscountPercent;
  final Color accentColor;
  final IconData icon;

  const GiftBoxSize({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.minProducts,
    required this.maxProducts,
    required this.packagingPrice,
    this.bundleDiscountPercent = 0,
    required this.accentColor,
    required this.icon,
  });

  String get capacityLabel => '$minProducts à $maxProducts produits';
}

/// Style d'emballage du coffret cadeau.
class GiftBoxPackaging {
  final String id;
  final String name;
  final String subtitle;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final bool christmasOnly;

  const GiftBoxPackaging({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    this.christmasOnly = false,
  });
}

/// Couleur du ruban de finition du coffret.
class GiftBoxRibbon {
  final String id;
  final String name;
  final Color color;

  const GiftBoxRibbon({
    required this.id,
    required this.name,
    required this.color,
  });
}

/// Un produit placé dans un coffret personnalisé avec sa teinte choisie.
class GiftBoxItem {
  final Product product;
  final String? selectedShade;
  final Color? selectedShadeColor;

  const GiftBoxItem({
    required this.product,
    this.selectedShade,
    this.selectedShadeColor,
  });

  String get displayShade => selectedShade ?? product.shade ?? 'Standard';
}

/// Coffret cadeau personnalisé prêt à être ajouté au panier.
class CustomGiftBox {
  final String id;
  final GiftBoxSize size;
  final List<GiftBoxItem> items;
  final GiftBoxPackaging packaging;
  final GiftBoxRibbon ribbon;
  final bool includeGiftCard;
  final String giftMessage;

  const CustomGiftBox({
    required this.id,
    required this.size,
    required this.items,
    required this.packaging,
    required this.ribbon,
    this.includeGiftCard = false,
    this.giftMessage = '',
  });

  /// Somme des prix des produits inclus dans le coffret.
  double get productsTotal =>
      items.fold(0.0, (sum, item) => sum + item.product.price);

  /// Prix de l'emballage luxe.
  double get packagingPrice => size.packagingPrice;

  /// Remise éventuelle liée au format du coffret.
  double get bundleDiscount =>
      productsTotal * (size.bundleDiscountPercent / 100.0);

  /// Prix final du coffret = produits + emballage - remise éventuelle.
  double get totalPrice =>
      (productsTotal + packagingPrice - bundleDiscount).clamp(0.0, 999999.0);

  /// Retourne le nombre d'unités de chaque produit (par product.id) dans un coffret.
  /// Utilisé pour vérifier précisément le stock disponible dans le panier.
  Map<int, int> get productCounts {
    final counts = <int, int>{};
    for (final item in items) {
      counts[item.product.id] = (counts[item.product.id] ?? 0) + 1;
    }
    return counts;
  }
}
