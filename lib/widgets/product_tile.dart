import 'package:flutter/material.dart';
import '../models/product.dart';
import 'favorite_button.dart';
import 'product_image.dart';
import 'rating_stars.dart';

/// Carte produit affichée dans la grille de la boutique et des favoris.
class ProductTile extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;

  const ProductTile({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E1E5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB84A62).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Zone image + badge (Nouveau / Épuisé) + bouton Favori
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'product-${product.id}',
                        child: ProductImage(product: product, borderRadius: 14),
                      ),
                      if (!product.inStock)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _buildBadge('Épuisé', const Color(0xFF5F5256)),
                        )
                      else if (product.isNew)
                        Positioned(
                          top: 8,
                          left: 8,
                          child:
                              _buildBadge('Nouveau', const Color(0xFFB84A62)),
                        ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: FavoriteButton(
                          isFavorite: isFavorite,
                          onPressed: onToggleFavorite,
                          hasBackground: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Zone informations produit
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFFB5838D),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B1E22),
                      ),
                    ),
                    const SizedBox(height: 4),
                    RatingStars(rating: product.rating, iconSize: 13),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB84A62),
                            ),
                          ),
                        ),
                        // Bouton d'ajout rapide au panier
                        InkWell(
                          onTap: product.inStock ? onQuickAdd : null,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: product.inStock
                                  ? const Color(0xFFB84A62)
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 16,
                              color: product.inStock
                                  ? Colors.white
                                  : Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
