import 'package:flutter/material.dart';

import '../models/product.dart';

/// Retourne une icône de secours adaptée à chaque catégorie maquillage.
IconData iconForCategory(String category) {
  switch (category) {
    case 'Lèvres':
      return Icons.favorite;
    case 'Yeux':
      return Icons.visibility;
    case 'Teint':
      return Icons.face_retouching_natural;
    case 'Accessoires':
      return Icons.brush;
    default:
      return Icons.auto_awesome;
  }
}

/// Affiche l'image locale du produit (thumbnail) ou une icône de secours si absente.
class ProductImage extends StatelessWidget {
  final Product product;
  final double borderRadius;

  const ProductImage({
    super.key,
    required this.product,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final path = product.thumbnail;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: double.infinity,
        color: const Color(0xFFFBF0F2),
        child: path != null
            ? Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildFallback();
                },
              )
            : _buildFallback(),
      ),
    );
  }

  Widget _buildFallback() {
    return Center(
      child: Icon(
        iconForCategory(product.category),
        size: 44,
        color: const Color(0xFFB84A62),
      ),
    );
  }
}
