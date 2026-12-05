import 'package:flutter/material.dart';

/// Modèle représentant un produit de maquillage dans la boutique.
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
  final String? shade; // teinte du produit (ex: "Rouge Framboise #04")
  final Color? shadeColor; // pastille de couleur associée à la teinte
  final bool isNew; // permet d'afficher un badge "Nouveau"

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
    this.isNew = false,
  });

  /// Getter : vrai si le produit est disponible en stock.
  bool get inStock => stock > 0;

  /// Getter : prix formaté en Dinars Tunisiens.
  String get formattedPrice => '${price.toStringAsFixed(2)} DT';
}
