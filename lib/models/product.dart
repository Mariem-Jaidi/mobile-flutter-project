import 'package:flutter/material.dart';

/// Représente une teinte sélectionnable pour un produit de maquillage.
class ProductShade {
  final String name;
  final Color color;

  const ProductShade({required this.name, required this.color});
}

/// Modèle représentant un produit de maquillage dans la boutique Aura Beauty.
class Product {
  final int id;
  final String title;
  final String brand;
  final String description;
  final String category;
  final double price;
  final double? rating; // optionnel : null si le produit n'est pas encore noté
  final int stock;
  final String? thumbnail; // chemin vers l'image locale dans assets/images/
  final String? shade; // teinte par défaut (ex: "Rouge Framboise #04")
  final Color? shadeColor; // pastille de couleur de la teinte par défaut
  final List<ProductShade> availableShades; // teintes sélectionnables
  final bool isNew; // permet d'afficher un badge "Nouveau"
  final bool isChristmasEdition; // badge festif pendant la période de Noël
  final bool isGiftIdea; // mise en avant dans "Idées cadeaux"

  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.description,
    required this.category,
    required this.price,
    this.rating,
    this.stock = 0,
    this.thumbnail,
    this.shade,
    this.shadeColor,
    this.availableShades = const [],
    this.isNew = false,
    this.isChristmasEdition = false,
    this.isGiftIdea = false,
  });

  /// Retourne la liste complète des teintes disponibles (avec repli sur la teinte par défaut).
  List<ProductShade> get shades {
    if (availableShades.isNotEmpty) return availableShades;
    if (shade != null) {
      return [
        ProductShade(
          name: shade!,
          color: shadeColor ?? const Color(0xFFB84A62),
        ),
      ];
    }
    return const [];
  }

  /// Getter : vrai si le produit est disponible en stock.
  bool get inStock => stock > 0;

  /// Getter : prix formaté en Dinars Tunisiens.
  String get formattedPrice => '${price.toStringAsFixed(2)} DT';
}
