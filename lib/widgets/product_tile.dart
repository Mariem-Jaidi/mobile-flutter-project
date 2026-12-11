import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/aura_theme.dart';
import 'favorite_button.dart';
import 'premium_animations.dart';
import 'product_image.dart';
import 'rating_stars.dart';

/// Carte produit affichée dans la grille de la boutique et des favoris.
/// Intègre un effet de pression subtil, un badge Christmas optionnel
/// et la position source pour l'animation d'ajout au panier.
class ProductTile extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;
  final void Function(Offset globalPosition)? onQuickAddWithPosition;
  final bool showChristmasBadge;
  final String heroTagPrefix;

  const ProductTile({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onQuickAdd,
    this.onQuickAddWithPosition,
    this.showChristmasBadge = false,
    this.heroTagPrefix = 'product',
  });

  @override
  Widget build(BuildContext context) {
    return PressScaleButton(
      pressedScale: 0.98,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: (showChristmasBadge && product.isChristmasEdition)
                ? AuraColors.champagneGold.withValues(alpha: 0.6)
                : AuraColors.softBorder,
          ),
          boxShadow: AuraStyles.softCardShadow(),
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
                // Zone image + badge (Épuisé / Christmas / Nouveau) + bouton Favori
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: '$heroTagPrefix-${product.id}',
                          child: ProductImage(
                            product: product,
                            borderRadius: 14,
                          ),
                        ),
                        if (!product.inStock)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: _buildBadge(
                              'Épuisé',
                              const Color(0xFF5F5256),
                            ),
                          )
                        else if (showChristmasBadge &&
                            product.isChristmasEdition)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: _buildBadge(
                              'Christmas ✨',
                              AuraColors.deepBurgundy,
                              borderColor: AuraColors.champagneGold,
                            ),
                          )
                        else if (product.isNew)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: _buildBadge(
                              'Nouveau',
                              AuraColors.primaryRose,
                            ),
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
                          color: AuraColors.deepEspresso,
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
                                color: AuraColors.deepBurgundy,
                              ),
                            ),
                          ),
                          Builder(
                            builder: (btnCtx) => InkWell(
                              onTap: product.inStock
                                  ? () {
                                      if (onQuickAddWithPosition != null) {
                                        final box =
                                            btnCtx.findRenderObject()
                                                as RenderBox?;
                                        if (box != null) {
                                          final pos = box.localToGlobal(
                                            box.size.center(Offset.zero),
                                          );
                                          onQuickAddWithPosition!(pos);
                                          return;
                                        }
                                      }
                                      onQuickAdd();
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: product.inStock
                                      ? AuraColors.deepBurgundy
                                      : Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 16,
                                  color: product.inStock
                                      ? AuraColors.ivoryWhite
                                      : Colors.grey[600],
                                ),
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
      ),
    );
  }

  Widget _buildBadge(String text, Color color, {Color? borderColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != null
            ? Border.all(color: borderColor, width: 0.9)
            : null,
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
