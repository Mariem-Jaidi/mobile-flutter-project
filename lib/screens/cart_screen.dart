import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/reward.dart';
import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_image.dart';

/// Vue du panier Aura Beauty :
/// - Affiche les produits maquillage ET les coffrets cadeaux personnalisés
/// - Gère les quantités avec vérification croisée des stocks
/// - Permet d'appliquer ou retirer un code promotionnel
/// - Calcule sous-total, réduction, frais de livraison et total final
class CartScreen extends StatefulWidget {
  final List<CartItem> items;
  final FestiveController festiveController;
  final void Function(CartItem item) onIncrement;
  final void Function(CartItem item) onDecrement;
  final void Function(CartItem item) onRemove;
  final void Function(CartItem item) onEditGiftBox;
  final VoidCallback onCreateGiftBox;
  final VoidCallback onCheckout;
  final VoidCallback onBrowseShop;
  final VoidCallback onOpenRewards;

  const CartScreen({
    super.key,
    required this.items,
    required this.festiveController,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onEditGiftBox,
    required this.onCreateGiftBox,
    required this.onCheckout,
    required this.onBrowseShop,
    required this.onOpenRewards,
  });

  // Seuil pour bénéficier de la livraison gratuite (conservé)
  static const double freeShippingThreshold = 150.0;
  static const double shippingCost = 7.0;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  final Set<String> _expandedBoxIds = {};
  String? _promoFeedback;
  bool _promoFeedbackError = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyEnteredCode(double subtotal) {
    final result = widget.festiveController.applyPromoCode(
      _promoController.text,
      subtotal,
    );
    setState(() {
      _promoFeedback = result.message;
      _promoFeedbackError = !result.isValid;
      if (result.isValid) {
        _promoController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return _buildEmptyCart();
    }

    return AnimatedBuilder(
      animation: widget.festiveController,
      builder: (context, _) {
        final subtotal = cartTotal(widget.items);
        final appliedReward = widget.festiveController.appliedReward;

        final discount = appliedReward?.computeDiscount(subtotal) ?? 0.0;
        final freeShippingFromThreshold =
            subtotal >= CartScreen.freeShippingThreshold;
        final freeShippingFromPromo =
            appliedReward?.grantsFreeShipping(subtotal) ?? false;
        final isFreeShipping =
            freeShippingFromThreshold || freeShippingFromPromo;

        final delivery = isFreeShipping ? 0.0 : CartScreen.shippingCost;
        final total = (subtotal - discount + delivery).clamp(0.0, 999999.0);
        final remaining = CartScreen.freeShippingThreshold - subtotal;

        return Column(
          children: [
            // Bandeau d'information sur la livraison gratuite
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isFreeShipping
                        ? Icons.celebration_rounded
                        : Icons.local_shipping_outlined,
                    color: AuraColors.deepBurgundy,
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
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Liste des articles (produits + coffrets) + section code promo
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  for (final item in widget.items) ...[
                    Dismissible(
                      key: ValueKey(item.lineKey),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => widget.onRemove(item),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AuraColors.errorRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: AuraColors.errorRed,
                        ),
                      ),
                      child: item.isGiftBox
                          ? _buildGiftBoxCard(item)
                          : _buildProductCard(item),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Raccourci rapide pour composer un coffret cadeau depuis le panier
                  InkWell(
                    onTap: widget.onCreateGiftBox,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AuraColors.creamBeige,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AuraColors.champagneGold.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.redeem_rounded,
                            color: AuraColors.deepBurgundy,
                            size: 22,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Créer un coffret cadeau personnalisé',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: AuraColors.deepEspresso,
                                  ),
                                ),
                                Text(
                                  'Emballage luxe, ruban & carte message au choix',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AuraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AuraColors.deepBurgundy,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Section Code Promotionnel
                  _buildPromoSection(subtotal, appliedReward),
                ],
              ),
            ),

            // Récapitulatif de commande
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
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
                  _summaryRow(
                    'Sous-total',
                    '${subtotal.toStringAsFixed(2)} DT',
                  ),
                  if (discount > 0) ...[
                    const SizedBox(height: 6),
                    _summaryRow(
                      'Réduction (${appliedReward?.promoCode})',
                      '-${discount.toStringAsFixed(2)} DT',
                      valueColor: AuraColors.successGreen,
                    ),
                  ],
                  if (appliedReward?.type == RewardType.freeProduct &&
                      subtotal >= (appliedReward?.minOrderAmount ?? 0)) ...[
                    const SizedBox(height: 6),
                    _summaryRow(
                      'Cadeau inclus',
                      appliedReward!.title,
                      valueColor: AuraColors.deepBurgundy,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Livraison',
                    isFreeShipping
                        ? 'Gratuite'
                        : '${delivery.toStringAsFixed(2)} DT',
                    valueColor: isFreeShipping ? AuraColors.successGreen : null,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: AuraColors.softBorder),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AuraColors.deepEspresso,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          '${total.toStringAsFixed(2)} DT',
                          key: ValueKey(total.toStringAsFixed(2)),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: AuraColors.deepBurgundy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.onCheckout,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Valider la commande'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Carte d'un produit maquillage standard dans le panier.
  Widget _buildProductCard(CartItem item) {
    final p = item.product!;
    final canAddMore = availableStockForProduct(p, widget.items) > 0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuraColors.softBorder),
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
                          color: AuraColors.deepEspresso,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => widget.onRemove(item),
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
                if (item.subtitle != null)
                  Row(
                    children: [
                      if (item.selectedShadeColor != null ||
                          p.shadeColor != null) ...[
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: item.selectedShadeColor ?? p.shadeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AuraColors.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${item.totalPrice.toStringAsFixed(2)} DT',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                    const Spacer(),
                    _buildQuantityControls(
                      quantity: item.quantity,
                      canIncrement: canAddMore,
                      onDecrement: () => widget.onDecrement(item),
                      onIncrement: () => widget.onIncrement(item),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Carte dédiée à un coffret cadeau personnalisé dans le panier.
  Widget _buildGiftBoxCard(CartItem item) {
    final box = item.giftBox!;
    final isExpanded = _expandedBoxIds.contains(box.id);
    final canAddMore = canIncrementGiftBox(item, widget.items);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.7),
        ),
        boxShadow: AuraStyles.softCardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Miniature visuelle du coffret
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [
                      box.packaging.primaryColor,
                      box.packaging.secondaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: box.ribbon.color, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.card_giftcard_rounded,
                      color: box.packaging.accentColor,
                      size: 28,
                    ),
                    Text(
                      '${box.items.length} prod.',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color:
                            box.packaging.primaryColor.computeLuminance() > 0.65
                            ? AuraColors.darkBurgundy
                            : AuraColors.ivoryWhite,
                      ),
                    ),
                  ],
                ),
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
                            box.size.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AuraColors.deepEspresso,
                            ),
                          ),
                        ),
                        Tooltip(
                          message: 'Modifier le coffret',
                          child: InkWell(
                            onTap: () => widget.onEditGiftBox(item),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.edit_outlined,
                                size: 19,
                                color: AuraColors.deepBurgundy,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => widget.onRemove(item),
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
                    Text(
                      '${box.packaging.name} · Ruban ${box.ribbon.name}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AuraColors.mutedText,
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
                            color: AuraColors.deepBurgundy,
                          ),
                        ),
                        const Spacer(),
                        _buildQuantityControls(
                          quantity: item.quantity,
                          canIncrement: canAddMore,
                          onDecrement: () => widget.onDecrement(item),
                          onIncrement: () => widget.onIncrement(item),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Bouton pour déplier / replier le contenu du coffret
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedBoxIds.remove(box.id);
                } else {
                  _expandedBoxIds.add(box.id);
                }
              });
            },
            child: Row(
              children: [
                Text(
                  isExpanded
                      ? 'Masquer le contenu du coffret'
                      : 'Voir le contenu du coffret (${box.items.length})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AuraColors.deepBurgundy,
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AuraColors.deepBurgundy,
                ),
              ],
            ),
          ),

          if (isExpanded) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final subItem in box.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 12,
                            color: AuraColors.champagneGold,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${subItem.product.title} (${subItem.displayShade})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AuraColors.deepEspresso,
                              ),
                            ),
                          ),
                          Text(
                            subItem.product.formattedPrice,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AuraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (box.includeGiftCard && box.giftMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Carte : « ${box.giftMessage} »',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          color: AuraColors.deepBurgundy,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPromoSection(double subtotal, Reward? appliedReward) {
    final availableCount = widget.festiveController.usablePromoRewards.length;

    return Container(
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
              const Icon(
                Icons.confirmation_number_outlined,
                size: 18,
                color: AuraColors.deepBurgundy,
              ),
              const SizedBox(width: 8),
              const Text(
                'Code promo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              const Spacer(),
              if (availableCount > 0)
                TextButton(
                  onPressed: widget.onOpenRewards,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Mes récompenses ($availableCount)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.deepBurgundy,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (appliedReward != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AuraColors.successGreen.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AuraColors.successGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${appliedReward.promoCode} · ${appliedReward.formattedValue}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AuraColors.successGreen,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.festiveController.removeAppliedPromoCode();
                      setState(() => _promoFeedback = null);
                    },
                    child: const Text(
                      'Retirer',
                      style: TextStyle(
                        color: AuraColors.deepBurgundy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Ex : AURA15',
                      isDense: true,
                      filled: true,
                      fillColor: AuraColors.ivoryWhite,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AuraColors.softBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AuraColors.softBorder,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _applyEnteredCode(subtotal),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Appliquer'),
                ),
              ],
            ),

          if (_promoFeedback != null) ...[
            const SizedBox(height: 8),
            Text(
              _promoFeedback!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _promoFeedbackError
                    ? AuraColors.errorRed
                    : AuraColors.successGreen,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuantityControls({
    required int quantity,
    required bool canIncrement,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AuraColors.ivoryWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AuraColors.softBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyButton(icon: Icons.remove, onTap: onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          _qtyButton(icon: Icons.add, onTap: canIncrement ? onIncrement : null),
        ],
      ),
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
          color: onTap != null ? AuraColors.deepEspresso : Colors.grey[400],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AuraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? AuraColors.deepEspresso,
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
              decoration: BoxDecoration(
                color: AuraColors.creamBeige,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: AuraColors.deepBurgundy,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Votre panier est vide',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AuraColors.deepEspresso,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Découvrez notre sélection maquillage et ajoutez vos produits ou coffrets personnalisés.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AuraColors.mutedText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: widget.onBrowseShop,
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Découvrir la boutique'),
            ),
          ],
        ),
      ),
    );
  }
}
