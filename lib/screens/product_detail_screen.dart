import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/aura_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/premium_animations.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

/// Page de détail d'un produit de maquillage Aura Beauty.
/// Conserve toutes les informations existantes et ajoute :
/// - Zoom interactif sur l'image du produit
/// - Sélection animée des teintes
/// - Animation du compteur de quantité
/// - Apparition progressive des sections
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool initialIsFavorite;
  final VoidCallback onToggleFavorite;
  final void Function(Product product, int quantity) onAddToCart;
  final void Function(Product product, int quantity, ProductShade? shade)?
  onAddToCartWithShade;
  final void Function(Product product, ProductShade? shade)?
  onCreateGiftBoxWithProduct;
  final bool showChristmasBadge;
  final String heroTagPrefix;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.initialIsFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
    this.onAddToCartWithShade,
    this.onCreateGiftBoxWithProduct,
    this.showChristmasBadge = false,
    this.heroTagPrefix = 'product',
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late bool isFavorite;
  int quantity = 1;
  ProductShade? selectedShade;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.initialIsFavorite;
    if (widget.product.shades.isNotEmpty) {
      selectedShade = widget.product.shades.first;
    }
  }

  void _handleToggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
    widget.onToggleFavorite();
  }

  void _openImageZoom() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (ctx) => Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 3.5,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ProductImage(
                    product: widget.product,
                    borderRadius: 24,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 18,
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final totalPrice = (p.price * quantity).toStringAsFixed(2);
    final shades = p.shades;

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
          // Photo principale du produit avec Hero + zoom interactif
          GestureDetector(
            onTap: _openImageZoom,
            child: Container(
              height: 290,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AuraColors.softBorder),
                boxShadow: AuraStyles.softCardShadow(),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '${widget.heroTagPrefix}-${p.id}',
                    child: ProductImage(product: p, borderRadius: 22),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AuraColors.darkBurgundy.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.zoom_in_rounded,
                            size: 15,
                            color: AuraColors.ivoryWhite,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Zoom',
                            style: TextStyle(
                              color: AuraColors.ivoryWhite,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Badges : Catégorie + Disponibilité + Nouveau / Christmas
          StaggeredFadeSlide(
            index: 0,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill(
                  label: p.category,
                  background: const Color(0xFFF9E6EA),
                  textColor: AuraColors.deepBurgundy,
                ),
                _pill(
                  label: p.inStock
                      ? 'En stock (${p.stock} disponibles)'
                      : 'Rupture de stock',
                  background: p.inStock
                      ? const Color(0xFFE7F5EC)
                      : const Color(0xFFFCE8E8),
                  textColor: p.inStock
                      ? AuraColors.successGreen
                      : AuraColors.errorRed,
                ),
                if (widget.showChristmasBadge && p.isChristmasEdition)
                  _pill(
                    label: 'Christmas Edition ✨',
                    background: AuraColors.deepBurgundy,
                    textColor: AuraColors.champagneGold,
                  )
                else if (p.isNew)
                  _pill(
                    label: 'Nouveau ✨',
                    background: AuraColors.primaryRose,
                    textColor: Colors.white,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Titre + Prix + Note
          StaggeredFadeSlide(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AuraColors.deepEspresso,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      p.formattedPrice,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                    const Spacer(),
                    RatingStars(rating: p.rating, iconSize: 18),
                  ],
                ),
              ],
            ),
          ),

          // Sélection interactive des teintes avec animation
          if (shades.isNotEmpty) ...[
            const SizedBox(height: 18),
            StaggeredFadeSlide(
              index: 2,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AuraColors.softBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color:
                                selectedShade?.color ??
                                p.shadeColor ??
                                AuraColors.primaryRose,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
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
                                color: AuraColors.mutedText,
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                selectedShade?.name ?? p.shade ?? '',
                                key: ValueKey(selectedShade?.name),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AuraColors.deepEspresso,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (shades.length > 1) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final shade in shades)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => selectedShade = shade),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedShade?.name == shade.name
                                        ? AuraColors.deepBurgundy
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: AnimatedScale(
                                  scale: selectedShade?.name == shade.name
                                      ? 1.12
                                      : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: shade.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Description
          StaggeredFadeSlide(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'À propos du produit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AuraColors.deepEspresso,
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
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Bandeau d'engagements beauté
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AuraColors.softBorder),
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

          // Raccourci direct pour offrir ce produit dans un coffret personnalisé
          if (p.inStock && widget.onCreateGiftBoxWithProduct != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () =>
                  widget.onCreateGiftBoxWithProduct!(p, selectedShade),
              icon: const Icon(Icons.redeem_rounded, size: 20),
              label: const Text('Offrir dans un coffret personnalisé'),
              style: OutlinedButton.styleFrom(
                backgroundColor: AuraColors.creamBeige,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ],
      ),

      // Barre inférieure : Sélecteur de quantité animé + Ajouter au panier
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
                if (p.inStock) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: AuraColors.ivoryWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AuraColors.softBorder),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                        ),
                        SizedBox(
                          width: 24,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: Text(
                              '$quantity',
                              key: ValueKey(quantity),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      p.inStock ? 'Ajouter · $totalPrice DT' : 'Produit épuisé',
                    ),
                    onPressed: p.inStock
                        ? () {
                            if (widget.onAddToCartWithShade != null) {
                              widget.onAddToCartWithShade!(
                                p,
                                quantity,
                                selectedShade,
                              );
                            } else {
                              widget.onAddToCart(p, quantity);
                            }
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
                        : null,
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
        Icon(icon, color: AuraColors.deepBurgundy, size: 22),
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
