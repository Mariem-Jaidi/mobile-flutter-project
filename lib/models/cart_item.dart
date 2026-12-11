import 'package:flutter/material.dart';

import 'gift_box.dart';
import 'product.dart';

/// Représente un article dans le panier :
/// - soit un produit maquillage standard (avec teinte choisie),
/// - soit un coffret cadeau personnalisé [CustomGiftBox].
class CartItem {
  final Product? product;
  final CustomGiftBox? giftBox;
  final String? selectedShade;
  final Color? selectedShadeColor;
  int quantity;

  CartItem({
    this.product,
    this.giftBox,
    this.selectedShade,
    this.selectedShadeColor,
    this.quantity = 1,
  }) : assert(
         product != null || giftBox != null,
         'Un article du panier doit contenir un produit ou un coffret cadeau.',
       );

  /// Vrai si cette ligne du panier représente un coffret personnalisé.
  bool get isGiftBox => giftBox != null;

  /// Identifiant unique de la ligne du panier (distingue les teintes et les coffrets).
  String get lineKey {
    if (giftBox != null) return 'giftbox_${giftBox!.id}';
    final shadeKey = selectedShade ?? product!.shade ?? 'default';
    return 'product_${product!.id}_$shadeKey';
  }

  /// Titre principal affiché dans le panier.
  String get title => isGiftBox ? giftBox!.size.name : product!.title;

  /// Sous-titre (teinte ou résumé du coffret).
  String? get subtitle {
    if (isGiftBox) {
      return '${giftBox!.items.length} produits · ${giftBox!.packaging.name}';
    }
    return selectedShade ?? product!.shade;
  }

  /// Prix unitaire (produit ou coffret).
  double get unitPrice => isGiftBox ? giftBox!.totalPrice : product!.price;

  /// Prix total de cette ligne du panier (prix unitaire × quantité).
  double get totalPrice => unitPrice * quantity;
}
