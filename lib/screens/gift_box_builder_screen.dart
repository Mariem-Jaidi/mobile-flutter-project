import 'package:flutter/material.dart';

import '../data/festive_data.dart';
import '../data/product_data.dart';
import '../models/cart_item.dart';
import '../models/gift_box.dart';
import '../models/product.dart';
import '../theme/aura_theme.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_image.dart';

/// Parcours interactif en 4 étapes : "Créez votre coffret" (Create Your Gift Box).
/// Retourne un [CustomGiftBox] via `Navigator.pop(context, giftBox)` lors de la validation.
///
/// Peut également être ouvert depuis une fiche produit via [initialProduct]
/// et [initialShade] pour pré-remplir le coffret avec ce produit.
class GiftBoxBuilderScreen extends StatefulWidget {
  final bool isChristmasSeason;
  final List<CartItem> existingCart;
  final CustomGiftBox? initialBox;
  final Product? initialProduct;
  final ProductShade? initialShade;

  const GiftBoxBuilderScreen({
    super.key,
    required this.isChristmasSeason,
    required this.existingCart,
    this.initialBox,
    this.initialProduct,
    this.initialShade,
  });

  @override
  State<GiftBoxBuilderScreen> createState() => _GiftBoxBuilderScreenState();
}

class _GiftBoxBuilderScreenState extends State<GiftBoxBuilderScreen> {
  int _step =
      0; // 0: Taille, 1: Produits, 2: Personnalisation, 3: Récapitulatif

  late GiftBoxSize _selectedSize;
  late List<GiftBoxItem> _selectedItems;
  late GiftBoxPackaging _selectedPackaging;
  late GiftBoxRibbon _selectedRibbon;
  late bool _includeGiftCard;
  late TextEditingController _messageController;

  // Filtres de l'étape 2
  String _searchQuery = '';
  String? _categoryFilter;
  final TextEditingController _searchController = TextEditingController();
  bool _justAddedPulse = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialBox;
    _selectedSize =
        initial?.size ?? FestiveData.giftBoxSizes[1]; // Glam par défaut
    _selectedItems = initial != null ? List.of(initial.items) : [];

    // Si lancé depuis une fiche produit, on place déjà le produit dans le coffret
    if (initial == null && widget.initialProduct != null) {
      final p = widget.initialProduct!;
      if (availableStockForProduct(p, widget.existingCart) > 0) {
        _selectedItems.add(
          GiftBoxItem(
            product: p,
            selectedShade: widget.initialShade?.name ?? p.shade,
            selectedShadeColor: widget.initialShade?.color ?? p.shadeColor,
          ),
        );
      }
    }

    _selectedPackaging =
        initial?.packaging ??
        (widget.isChristmasSeason
            ? FestiveData.giftBoxPackagings.last
            : FestiveData.giftBoxPackagings.first);
    _selectedRibbon = initial?.ribbon ?? FestiveData.giftBoxRibbons.first;
    _includeGiftCard = initial?.includeGiftCard ?? true;
    _messageController = TextEditingController(
      text:
          initial?.giftMessage ??
          (widget.isChristmasSeason
              ? FestiveData.giftMessagePresets.first
              : FestiveData.giftMessagePresets[1]),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Calcule le stock encore disponible pour un produit en tenant compte
  /// à la fois du panier existant et des produits déjà placés dans ce coffret.
  int _remainingStockFor(Product product) {
    final availableFromCart = availableStockForProduct(
      product,
      widget.existingCart,
      excludingGiftBoxId: widget.initialBox?.id,
    );
    final alreadyInThisBox = _selectedItems
        .where((it) => it.product.id == product.id)
        .length;
    final remaining = availableFromCart - alreadyInThisBox;
    return remaining < 0 ? 0 : remaining;
  }

  List<GiftBoxPackaging> get _availablePackagings => FestiveData
      .giftBoxPackagings
      .where((p) => !p.christmasOnly || widget.isChristmasSeason)
      .toList();

  CustomGiftBox _buildCurrentBox() {
    return CustomGiftBox(
      id:
          widget.initialBox?.id ??
          'box_${DateTime.now().millisecondsSinceEpoch}',
      size: _selectedSize,
      items: List.unmodifiable(_selectedItems),
      packaging: _selectedPackaging,
      ribbon: _selectedRibbon,
      includeGiftCard: _includeGiftCard,
      giftMessage: _includeGiftCard ? _messageController.text.trim() : '',
    );
  }

  Future<void> _selectProductForBox(Product product) async {
    if (_selectedItems.length >= _selectedSize.maxProducts) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Votre ${_selectedSize.name} est complet (${_selectedSize.maxProducts} produits maximum).',
          ),
        ),
      );
      return;
    }
    if (_remainingStockFor(product) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stock insuffisant pour ${product.title}.')),
      );
      return;
    }

    ProductShade? chosenShade;
    final shades = product.shades;
    if (shades.length > 1) {
      chosenShade = await _showShadePickerSheet(product, shades);
      if (chosenShade == null) return;
    } else if (shades.isNotEmpty) {
      chosenShade = shades.first;
    }

    setState(() {
      _selectedItems.add(
        GiftBoxItem(
          product: product,
          selectedShade: chosenShade?.name ?? product.shade,
          selectedShadeColor: chosenShade?.color ?? product.shadeColor,
        ),
      );
      _justAddedPulse = true;
    });

    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) setState(() => _justAddedPulse = false);
    });
  }

  Future<ProductShade?> _showShadePickerSheet(
    Product product,
    List<ProductShade> shades,
  ) {
    return showModalBottomSheet<ProductShade>(
      context: context,
      backgroundColor: AuraColors.ivoryWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choisissez une teinte',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.title,
                style: const TextStyle(
                  fontSize: 13,
                  color: AuraColors.mutedText,
                ),
              ),
              const SizedBox(height: 14),
              for (final shade in shades)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: shade.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: AuraStyles.softCardShadow(),
                    ),
                  ),
                  title: Text(
                    shade.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AuraColors.deepEspresso,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AuraColors.deepBurgundy,
                  ),
                  onTap: () => Navigator.pop(ctx, shade),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndCloseBox() async {
    final giftBox = _buildCurrentBox();

    // Animation de fermeture du coffret avec ruban et étoiles dorées
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BoxClosingCelebrationDialog(box: giftBox),
    );

    if (mounted) {
      Navigator.pop(context, giftBox);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = ['Format', 'Produits', 'Style', 'Résumé'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialBox != null
              ? 'Modifier mon coffret'
              : 'Créez votre coffret',
        ),
      ),
      body: Column(
        children: [
          // Indicateur des 4 étapes
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              children: [
                for (var i = 0; i < stepTitles.length; i++) ...[
                  Expanded(
                    child: InkWell(
                      onTap: i <= _step
                          ? () => setState(() => _step = i)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= _step
                                  ? AuraColors.deepBurgundy
                                  : AuraColors.softBorder,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${i + 1}. ${stepTitles[i]}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: i == _step
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: i <= _step
                                  ? AuraColors.deepBurgundy
                                  : AuraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < stepTitles.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),

          // Contenu de l'étape active
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: switch (_step) {
                0 => _buildStep1Size(),
                1 => _buildStep2Products(),
                2 => _buildStep3Personalize(),
                _ => _buildStep4Summary(),
              },
            ),
          ),

          // Barre de navigation inférieure
          _buildBottomActionBar(),
        ],
      ),
    );
  }

  // ===========================================================================
  // ÉTAPE 1 : CHOISIR LA TAILLE DU COFFRET (AVEC ILLUSTRATION SUR MESURE)
  // ===========================================================================
  Widget _buildStep1Size() {
    return ListView(
      key: const ValueKey('step_size'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        const Text(
          'Choisissez votre écrin beauté',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AuraColors.deepEspresso,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _selectedItems.isNotEmpty
              ? '${_selectedItems.first.product.title} est déjà prêt dans votre coffret ✨'
              : 'Sélectionnez le format adapté au nombre de produits que vous souhaitez offrir.',
          style: const TextStyle(fontSize: 13.5, color: AuraColors.mutedText),
        ),
        const SizedBox(height: 16),
        for (var idx = 0; idx < FestiveData.giftBoxSizes.length; idx++) ...[
          _buildSizeCard(FestiveData.giftBoxSizes[idx], tierIndex: idx),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildSizeCard(GiftBoxSize size, {required int tierIndex}) {
    final isSelected = _selectedSize.id == size.id;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedSize = size;
          if (_selectedItems.length > size.maxProducts) {
            _selectedItems = _selectedItems.sublist(0, size.maxProducts);
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AuraColors.deepBurgundy : AuraColors.softBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? AuraStyles.softCardShadow(AuraColors.deepBurgundy)
              : null,
        ),
        child: Row(
          children: [
            // Illustration miniature proportionnelle du coffret (Mini / Glam / Luxury)
            _GiftBoxTierIllustration(
              tierIndex: tierIndex,
              accentColor: size.accentColor,
              slotCount: size.maxProducts,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          size.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AuraColors.deepEspresso,
                          ),
                        ),
                      ),
                      Text(
                        '+${size.packagingPrice.toStringAsFixed(0)} DT',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AuraColors.deepBurgundy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${size.capacityLabel} · ${size.tagline}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.champagneGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    size.description,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AuraColors.mutedText,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // ÉTAPE 2 : CHOISIR LES PRODUITS (AVEC EMPLACEMENTS VISUELS ANIMÉS)
  // ===========================================================================
  Widget _buildStep2Products() {
    final byCat = _categoryFilter == null
        ? products
        : byCategory(products, _categoryFilter!);
    final visibles = searchProducts(byCat, _searchQuery);
    final selectedCount = _selectedItems.length;
    final maxCount = _selectedSize.maxProducts;
    final progress = (selectedCount / maxCount).clamp(0.0, 1.0);

    return Column(
      key: const ValueKey('step_products'),
      children: [
        // Emplacements visuels du coffret + barre de progression animée
        AnimatedScale(
          scale: _justAddedPulse ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 220),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AuraColors.creamBeige,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AuraColors.champagneGold.withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$selectedCount/$maxCount produits sélectionnés',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: AuraColors.deepEspresso,
                      ),
                    ),
                    Text(
                      selectedCount < _selectedSize.minProducts
                          ? 'Min. ${_selectedSize.minProducts} requis'
                          : '${maxCount - selectedCount} place${maxCount - selectedCount > 1 ? 's' : ''} restante${maxCount - selectedCount > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white,
                    valueColor: const AlwaysStoppedAnimation(
                      AuraColors.deepBurgundy,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Emplacements visuels du coffret montrant les photos des produits ajoutés
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: maxCount,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, slotIdx) {
                      final hasItem = slotIdx < _selectedItems.length;
                      if (!hasItem) {
                        return Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AuraColors.champagneGold.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: AuraColors.mutedText,
                          ),
                        );
                      }

                      final boxItem = _selectedItems[slotIdx];
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(
                          'slot_${slotIdx}_${boxItem.product.id}_${boxItem.displayShade}',
                        ),
                        tween: Tween(begin: 0.5, end: 1.0),
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AuraColors.deepBurgundy,
                                  width: 1.5,
                                ),
                              ),
                              child: ProductImage(
                                product: boxItem.product,
                                borderRadius: 12,
                              ),
                            ),
                            // Pastille de la teinte sélectionnée
                            Positioned(
                              left: 3,
                              bottom: 3,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color:
                                      boxItem.selectedShadeColor ??
                                      AuraColors.primaryRose,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            // Bouton rapide pour retirer ce produit du coffret
                            Positioned(
                              top: -4,
                              right: -4,
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _selectedItems.removeAt(slotIdx),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AuraColors.darkBurgundy,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // Recherche & filtres catégorie
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Rechercher un produit à ajouter...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AuraColors.softBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AuraColors.softBorder),
              ),
            ),
          ),
        ),

        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              _filterChip('Tous', null),
              for (final cat in categories(products)) _filterChip(cat, cat),
            ],
          ),
        ),

        // Liste du catalogue
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: visibles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final p = visibles[index];
              final remaining = _remainingStockFor(p);
              final canAdd = remaining > 0 && selectedCount < maxCount;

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
                      width: 64,
                      height: 64,
                      child: ProductImage(product: p, borderRadius: 12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AuraColors.deepEspresso,
                            ),
                          ),
                          Text(
                            '${p.brand} · ${p.formattedPrice}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AuraColors.deepBurgundy,
                            ),
                          ),
                          Text(
                            remaining > 0
                                ? '$remaining en stock · ${p.shades.length} teinte${p.shades.length > 1 ? 's' : ''}'
                                : 'Indisponible',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: remaining > 0
                                  ? AuraColors.mutedText
                                  : AuraColors.errorRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: canAdd ? () => _selectProductForBox(p) : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      child: const Text('Ajouter'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, String? value) {
    final selected = _categoryFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AuraColors.deepBurgundy,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AuraColors.deepEspresso,
        ),
        onSelected: (_) => setState(() => _categoryFilter = value),
      ),
    );
  }

  // ===========================================================================
  // ÉTAPE 3 : PERSONNALISER LE COFFRET + APERÇU VISUEL DYNAMIQUE DES PRODUITS
  // ===========================================================================
  Widget _buildStep3Personalize() {
    final packagings = _availablePackagings;

    return ListView(
      key: const ValueKey('step_personalize'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        // Aperçu visuel dynamique montrant les vrais produits choisis dans le coffret
        _GiftBoxLivePreview(
          size: _selectedSize,
          items: _selectedItems,
          packaging: _selectedPackaging,
          ribbon: _selectedRibbon,
          message: _includeGiftCard ? _messageController.text.trim() : null,
        ),

        const SizedBox(height: 18),
        const Text(
          'Style d\'emballage',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AuraColors.deepEspresso,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final pack in packagings)
              InkWell(
                onTap: () => setState(() => _selectedPackaging = pack),
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 158,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedPackaging.id == pack.id
                          ? AuraColors.deepBurgundy
                          : AuraColors.softBorder,
                      width: _selectedPackaging.id == pack.id ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 28,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            colors: [pack.primaryColor, pack.secondaryColor],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pack.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AuraColors.deepEspresso,
                        ),
                      ),
                      Text(
                        pack.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AuraColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 18),
        const Text(
          'Couleur du ruban',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AuraColors.deepEspresso,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final ribbon in FestiveData.giftBoxRibbons)
              ChoiceChip(
                selected: _selectedRibbon.id == ribbon.id,
                showCheckmark: false,
                avatar: CircleAvatar(backgroundColor: ribbon.color, radius: 9),
                label: Text(ribbon.name),
                selectedColor: AuraColors.creamBeige,
                onSelected: (_) => setState(() => _selectedRibbon = ribbon),
              ),
          ],
        ),

        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: AuraColors.deepBurgundy,
          title: const Text(
            'Ajouter une carte cadeau personnalisée',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
          subtitle: const Text('Offerte avec votre coffret Aura Beauty'),
          value: _includeGiftCard,
          onChanged: (v) => setState(() => _includeGiftCard = v),
        ),

        if (_includeGiftCard) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final preset in FestiveData.giftMessagePresets)
                ActionChip(
                  label: Text(preset, style: const TextStyle(fontSize: 11.5)),
                  backgroundColor: AuraColors.creamBeige,
                  onPressed: () {
                    setState(() => _messageController.text = preset);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _messageController,
            maxLines: 2,
            maxLength: 120,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Votre message personnalisé',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ===========================================================================
  // ÉTAPE 4 : RÉCAPITULATIF ET AJOUT AU PANIER
  // ===========================================================================
  Widget _buildStep4Summary() {
    final box = _buildCurrentBox();

    return ListView(
      key: const ValueKey('step_summary'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        _GiftBoxLivePreview(
          size: box.size,
          items: box.items,
          packaging: box.packaging,
          ribbon: box.ribbon,
          message: box.includeGiftCard ? box.giftMessage : null,
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AuraColors.softBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                box.size.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              Text(
                'Emballage ${box.packaging.name} · Ruban ${box.ribbon.name}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AuraColors.mutedText,
                ),
              ),
              const Divider(height: 22),

              // Liste détaillée des produits + teintes + prix individuels
              for (final item in box.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color:
                              item.selectedShadeColor ?? AuraColors.primaryRose,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              item.displayShade,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AuraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        item.product.formattedPrice,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),

              if (box.includeGiftCard && box.giftMessage.isNotEmpty) ...[
                const Divider(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.mail_outline_rounded,
                      size: 16,
                      color: AuraColors.champagneGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '« ${box.giftMessage} »',
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          color: AuraColors.deepEspresso,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const Divider(height: 22),
              _priceRow(
                'Produits (${box.items.length})',
                '${box.productsTotal.toStringAsFixed(2)} DT',
              ),
              const SizedBox(height: 6),
              _priceRow(
                'Emballage luxe',
                '+${box.packagingPrice.toStringAsFixed(2)} DT',
              ),
              if (box.bundleDiscount > 0) ...[
                const SizedBox(height: 6),
                _priceRow(
                  'Remise coffret (-${box.size.bundleDiscountPercent.toStringAsFixed(0)} %)',
                  '-${box.bundleDiscount.toStringAsFixed(2)} DT',
                  valueColor: AuraColors.successGreen,
                ),
              ],
              const Divider(height: 20),
              _priceRow(
                'Montant total du coffret',
                '${box.totalPrice.toStringAsFixed(2)} DT',
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _priceRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15.5 : 13.5,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            color: isTotal ? AuraColors.deepEspresso : AuraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            color:
                valueColor ??
                (isTotal ? AuraColors.deepBurgundy : AuraColors.deepEspresso),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar() {
    final canContinueProducts =
        _selectedItems.length >= _selectedSize.minProducts;

    return Container(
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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              if (_step > 0) ...[
                OutlinedButton(
                  onPressed: () =>
                      setState(() => _step = _step == 3 ? 1 : _step - 1),
                  child: Text(_step == 3 ? 'Modifier mon coffret' : 'Retour'),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: (_step == 1 && !canContinueProducts)
                      ? null
                      : () {
                          if (_step < 3) {
                            setState(() => _step++);
                          } else {
                            _confirmAndCloseBox();
                          }
                        },
                  child: Text(
                    _step == 3 ? 'Ajouter mon coffret au panier' : 'Continuer',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Illustration stylisée et proportionnelle de la taille du coffret (Mini / Glam / Luxury).
class _GiftBoxTierIllustration extends StatelessWidget {
  final int tierIndex;
  final Color accentColor;
  final int slotCount;

  const _GiftBoxTierIllustration({
    required this.tierIndex,
    required this.accentColor,
    required this.slotCount,
  });

  @override
  Widget build(BuildContext context) {
    final boxWidth = 42.0 + tierIndex * 7.0;
    final boxHeight = 36.0 + tierIndex * 6.0;

    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: AuraColors.creamBeige,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: boxWidth,
            height: boxHeight,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: accentColor, width: 1.5),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(width: 4, color: AuraColors.champagneGold),
                Container(height: 4, color: AuraColors.champagneGold),
              ],
            ),
          ),
          Positioned(
            bottom: 4,
            right: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AuraColors.darkBurgundy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '×$slotCount',
                style: const TextStyle(
                  color: AuraColors.champagneGold,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Aperçu visuel dynamique du coffret :
/// Affiche réellement les produits choisis (photos + pastilles de teintes)
/// nichés dans l'emballage sélectionné, avec le ruban, son nœud et la carte cadeau.
class _GiftBoxLivePreview extends StatelessWidget {
  final GiftBoxSize size;
  final List<GiftBoxItem> items;
  final GiftBoxPackaging packaging;
  final GiftBoxRibbon ribbon;
  final String? message;

  const _GiftBoxLivePreview({
    required this.size,
    required this.items,
    required this.packaging,
    required this.ribbon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = packaging.primaryColor.computeLuminance() > 0.65;
    final textColor = isLight ? AuraColors.darkBurgundy : AuraColors.ivoryWhite;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [packaging.primaryColor, packaging.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: packaging.accentColor, width: 1.6),
        boxShadow: AuraStyles.softCardShadow(packaging.primaryColor),
      ),
      child: Stack(
        children: [
          // Ruban vertical satiné avec nœud en haut
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 14,
                margin: const EdgeInsets.only(right: 22),
                decoration: BoxDecoration(
                  color: ribbon.color.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 11,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: ribbon.color,
                shape: BoxShape.circle,
                border: Border.all(color: AuraColors.ivoryWhite, width: 1.5),
              ),
              child: Icon(
                packaging.christmasOnly
                    ? Icons.ac_unit_rounded
                    : Icons.auto_awesome,
                size: 13,
                color: ribbon.color.computeLuminance() > 0.65
                    ? AuraColors.darkBurgundy
                    : AuraColors.ivoryWhite,
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    packaging.christmasOnly
                        ? Icons.park_rounded
                        : Icons.auto_awesome,
                    size: 15,
                    color: packaging.accentColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'AURA BEAUTY · ${packaging.name.toUpperCase()}',
                    style: TextStyle(
                      color: packaging.accentColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                size.name,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${items.length} produit${items.length > 1 ? 's' : ''} · Ruban ${ribbon.name}',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.88),
                  fontSize: 12,
                ),
              ),

              // Intérieur visuel du coffret : miniatures réelles des produits + teintes
              if (items.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(right: 42),
                  decoration: BoxDecoration(
                    color: AuraColors.ivoryWhite.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: packaging.accentColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in items)
                        Stack(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AuraColors.ivoryWhite,
                                  width: 1.4,
                                ),
                              ),
                              child: ProductImage(
                                product: item.product,
                                borderRadius: 9,
                              ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color:
                                      item.selectedShadeColor ??
                                      AuraColors.primaryRose,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.3,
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

              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  margin: const EdgeInsets.only(right: 42),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AuraColors.ivoryWhite.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AuraColors.champagneGold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    '« $message »',
                    style: const TextStyle(
                      color: AuraColors.darkBurgundy,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Animation élégante de fermeture du coffret cadeau avant son ajout au panier.
class _BoxClosingCelebrationDialog extends StatefulWidget {
  final CustomGiftBox box;

  const _BoxClosingCelebrationDialog({required this.box});

  @override
  State<_BoxClosingCelebrationDialog> createState() =>
      _BoxClosingCelebrationDialogState();
}

class _BoxClosingCelebrationDialogState
    extends State<_BoxClosingCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1100),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              Navigator.pop(context);
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          gradient: AuraStyles.burgundyLuxuryGradient,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AuraColors.champagneGold),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final closeT = Curves.easeOutBack.transform(
              (_controller.value / 0.65).clamp(0.0, 1.0),
            );
            final starT = ((_controller.value - 0.45) / 0.55).clamp(0.0, 1.0);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 110,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        bottom: 8,
                        child: Container(
                          width: 84,
                          height: 54,
                          decoration: BoxDecoration(
                            color: widget.box.packaging.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AuraColors.champagneGold),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6 + closeT * 24,
                        child: Container(
                          width: 92,
                          height: 20,
                          decoration: BoxDecoration(
                            color: widget.box.packaging.secondaryColor,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: AuraColors.champagneGold),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        child: Opacity(
                          opacity: closeT.clamp(0.0, 1.0),
                          child: Container(
                            width: 12,
                            height: 62,
                            color: widget.box.ribbon.color,
                          ),
                        ),
                      ),
                      if (starT > 0)
                        Positioned(
                          top: 0,
                          right: 6,
                          child: Opacity(
                            opacity: starT,
                            child: const Icon(
                              Icons.auto_awesome,
                              color: AuraColors.champagneGold,
                              size: 24,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Votre coffret est prêt ✨',
                  style: TextStyle(
                    color: AuraColors.ivoryWhite,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
