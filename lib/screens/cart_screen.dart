import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_image.dart';

/// Vue du panier : affiche les articles ajoutés, les quantités et le récapitulatif.
class CartScreen extends StatelessWidget {
  final List<CartItem> items;
  final void Function(Product product) onIncrement;
  final void Function(Product product) onDecrement;
  final void Function(Product product) onRemove;
  final VoidCallback onCheckout;
  final VoidCallback onBrowseShop;

  const CartScreen({
    super.key,
    required this.items,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onCheckout,
    required this.onBrowseShop,
  });

  // Seuil pour bénéficier de la livraison gratuite
  static const double freeShippingThreshold = 150.0;
  static const double shippingCost = 7.0;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _buildEmptyCart();
    }

    final subtotal = cartTotal(items);
    final isFreeShipping = subtotal >= freeShippingThreshold;
    final delivery = isFreeShipping ? 0.0 : shippingCost;
    final total = subtotal + delivery;
    final remaining = freeShippingThreshold - subtotal;

    return Column(
      children: [
        // Bandeau d'information sur la livraison gratuite
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9E6EA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                isFreeShipping
                    ? Icons.celebration_rounded
                    : Icons.local_shipping_outlined,
                color: const Color(0xFFB84A62),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isFreeShipping
                      ? 'Bravo ! Vous bénéficiez de la livraison gratuite ✨'
                      : 'Ajoutez ${remaining.toStringAsFixed(2)} DT pour la livraison gratuite',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF7A2E3F),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Liste des articles du panier
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              final p = item.product;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF3E1E5)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      height: 78,
                      child: ProductImage(product: p, borderRadius: 12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: Color(0xFF2B1E22),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => onRemove(p),
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: Color(0xFF9E8A90),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (p.shade != null)
                            Text(
                              p.shade!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF7D666C),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '${item.totalPrice.toStringAsFixed(2)} DT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: Color(0xFFB84A62),
                                ),
                              ),
                              const Spacer(),
                              // Contrôles - quantité +
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDF7F8),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFF3E1E5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _qtyButton(
                                      icon: Icons.remove,
                                      onTap: () => onDecrement(p),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    _qtyButton(
                                      icon: Icons.add,
                                      onTap: item.quantity < p.stock
                                          ? () => onIncrement(p)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // Récapitulatif de commande
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _summaryRow('Sous-total', '${subtotal.toStringAsFixed(2)} DT'),
              const SizedBox(height: 6),
              _summaryRow(
                'Livraison',
                isFreeShipping
                    ? 'Gratuite'
                    : '${delivery.toStringAsFixed(2)} DT',
                valueColor: isFreeShipping ? const Color(0xFF237A42) : null,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: Color(0xFFF3E1E5)),
              ),
              _summaryRow(
                'Total',
                '${total.toStringAsFixed(2)} DT',
                isBold: true,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onCheckout,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Valider la commande'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _qtyButton({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: onTap != null ? const Color(0xFF2B1E22) : Colors.grey[400],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: isBold ? const Color(0xFF2B1E22) : const Color(0xFF7D666C),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ??
                (isBold ? const Color(0xFFB84A62) : const Color(0xFF2B1E22)),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF9E6EA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: Color(0xFFB84A62),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Votre panier est vide',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2B1E22),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Découvrez notre sélection maquillage et ajoutez vos produits préférés.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7D666C),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onBrowseShop,
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Découvrir la boutique'),
            ),
          ],
        ),
      ),
    );
  }
}
