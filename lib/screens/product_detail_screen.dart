import 'package:flutter/material.dart';
import '../models/product.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

/// Page de détail d'un produit de maquillage.
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool initialIsFavorite;
  final VoidCallback onToggleFavorite;
  final void Function(Product product, int quantity) onAddToCart;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.initialIsFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late bool isFavorite;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.initialIsFavorite;
  }

  void _handleToggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
    widget.onToggleFavorite();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final totalPrice = (p.price * quantity).toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.brand),
        actions: [
          FavoriteButton(
            isFavorite: isFavorite,
            onPressed: _handleToggleFavorite,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Photo principale du produit avec animation Hero
          Container(
            height: 290,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF3E1E5)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB84A62).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Hero(
              tag: 'product-${p.id}',
              child: ProductImage(product: p, borderRadius: 22),
            ),
          ),

          const SizedBox(height: 18),

          // Badges : Catégorie + Disponibilité + Nouveau
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                label: p.category,
                background: const Color(0xFFF9E6EA),
                textColor: const Color(0xFFB84A62),
              ),
              _pill(
                label: p.inStock
                    ? 'En stock (${p.stock} disponibles)'
                    : 'Rupture de stock',
                background: p.inStock
                    ? const Color(0xFFE7F5EC)
                    : const Color(0xFFFCE8E8),
                textColor: p.inStock
                    ? const Color(0xFF237A42)
                    : const Color(0xFFC0392B),
              ),
              if (p.isNew)
                _pill(
                  label: 'Nouveau ✨',
                  background: const Color(0xFFB84A62),
                  textColor: Colors.white,
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Titre du produit
          Text(
            p.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2B1E22),
            ),
          ),

          const SizedBox(height: 8),

          // Prix + Étoiles
          Row(
            children: [
              Text(
                p.formattedPrice,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB84A62),
                ),
              ),
              const Spacer(),
              RatingStars(rating: p.rating, iconSize: 18),
            ],
          ),

          // Teinte du produit (si renseignée)
          if (p.shade != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3E1E5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: p.shadeColor ?? const Color(0xFFB84A62),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Teinte sélectionnée',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7D666C),
                        ),
                      ),
                      Text(
                        p.shade!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B1E22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Description
          const Text(
            'À propos du produit',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2B1E22),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            p.description,
            style: const TextStyle(
              fontSize: 15,
              height: 1.55,
              color: Color(0xFF5A484E),
            ),
          ),

          const SizedBox(height: 22),

          // Bandeau d'engagements beauté
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF3E1E5)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _InfoFeature(
                  icon: Icons.verified_outlined,
                  label: 'Authentique',
                ),
                _InfoFeature(
                  icon: Icons.cruelty_free_outlined,
                  label: 'Cruelty-Free',
                ),
                _InfoFeature(
                  icon: Icons.local_shipping_outlined,
                  label: 'Livraison 24h',
                ),
              ],
            ),
          ),
        ],
      ),

      // Barre inférieure : Sélecteur de quantité + Ajouter au panier
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Sélecteur de quantité (- 1 +)
                if (p.inStock) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF7F8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF3E1E5)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: quantity < p.stock
                              ? () => setState(() => quantity++)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Bouton principal d'ajout au panier
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      p.inStock
                          ? 'Ajouter · $totalPrice DT'
                          : 'Produit épuisé',
                    ),
                    onPressed: p.inStock
                        ? () {
                            widget.onAddToCart(p, quantity);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${p.title} (×$quantity) ajouté au panier',
                                  ),
                                ),
                              );
                          }
                        : null, // null grise automatiquement le bouton
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill({
    required String label,
    required Color background,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoFeature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFB84A62), size: 22),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF5A484E),
          ),
        ),
      ],
    );
  }
}
