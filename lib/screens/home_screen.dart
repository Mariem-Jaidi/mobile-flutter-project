import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../data/product_data.dart';
import '../models/cart_item.dart';
import '../models/gift_box.dart';
import '../models/product.dart';
import '../services/christmas_audio_service.dart';
import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';
import '../utils/catalog_utils.dart';
import '../widgets/christmas_intro_overlay.dart';
import '../widgets/demo_mode_sheet.dart';
import '../widgets/premium_animations.dart';
import '../widgets/product_image.dart';
import '../widgets/product_tile.dart';
import '../widgets/snowfall_overlay.dart';
import '../widgets/twinkling_tree_button.dart';
import 'advent_calendar_screen.dart';
import 'cart_screen.dart';
import 'gift_box_builder_screen.dart';
import 'product_detail_screen.dart';
import 'rewards_screen.dart';
import 'spin_win_screen.dart';

/// Écran principal de la boutique Aura Beauty.
/// Conserve les 3 onglets existants (Boutique, Favoris, Panier), la recherche,
/// les filtres, les favoris et le panier, tout en intégrant :
/// - L'expérience Christmas immersive (intro, icône sapin, bannière & neige)
/// - La section « La magie des fêtes » (Calendrier de l'Avent, Spin & Win, Coffrets)
/// - Les récompenses centralisées & codes promotionnels
/// - Les micro-interactions premium (fly-to-cart, rebond du panier, confettis)
class HomeScreen extends StatefulWidget {
  final FestiveController? festiveController;

  const HomeScreen({super.key, this.festiveController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int currentTab = 0; // 0: Boutique, 1: Favoris, 2: Panier
  String? selectedCategory;
  String searchQuery = '';

  final TextEditingController searchController = TextEditingController();
  final List<int> favoriteIds = [];
  final List<CartItem> cart = [];

  late final FestiveController _festiveController;
  late final bool _ownsController;
  final ChristmasAudioService _audioService = ChristmasAudioService();
  bool _showChristmasIntro = false;
  bool _ambientEffectsReady = false;

  // Animation de rebond de l'icône panier lors d'un ajout
  final GlobalKey _cartIconKey = GlobalKey();
  late final AnimationController _cartBounceController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsController = widget.festiveController == null;
    _festiveController = widget.festiveController ?? FestiveController();
    _festiveController.addListener(_syncChristmasMusic);
    _cartBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _initFestiveExperience();
  }

  Future<void> _initFestiveExperience() async {
    final loadedFromStorage = await _festiveController.init();
    if (!mounted) return;
    if (loadedFromStorage) {
      setState(() {
        _ambientEffectsReady = true;
        if (_festiveController.shouldAutoShowIntro) {
          _showChristmasIntro = true;
        }
      });
      _syncChristmasMusic();
    }
  }

  /// Synchronise la musique de Noël en boucle (intro + navigation boutique)
  /// avec la saison active et la préférence sonore de l'utilisateur.
  void _syncChristmasMusic() {
    if (!_ambientEffectsReady) return;
    final shouldPlay =
        _festiveController.isChristmasSeason &&
        _festiveController.isSoundEnabled;

    if (shouldPlay) {
      const volume = 1.0;
      if (!_audioService.isPlaying) {
        _audioService.play(volume: volume, loop: true);
      } else {
        _audioService.setVolume(volume);
      }
    } else {
      _audioService.stop();
    }
  }

  void _toggleSound() {
    _festiveController.setSoundEnabled(!_festiveController.isSoundEnabled);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _audioService.pause();
    } else if (state == AppLifecycleState.resumed) {
      if (_festiveController.isChristmasSeason &&
          _festiveController.isSoundEnabled) {
        _audioService.resume();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _festiveController.removeListener(_syncChristmasMusic);
    searchController.dispose();
    _cartBounceController.dispose();
    _audioService.dispose();
    if (_ownsController) {
      _festiveController.dispose();
    }
    super.dispose();
  }

  // ===========================================================================
  // GESTION DES FAVORIS
  // ===========================================================================
  bool _isFavorite(int productId) => favoriteIds.contains(productId);

  void _toggleFavorite(int productId) {
    setState(() {
      if (favoriteIds.contains(productId)) {
        favoriteIds.remove(productId);
      } else {
        favoriteIds.add(productId);
      }
    });
  }

  // ===========================================================================
  // GESTION DU PANIER (PRODUITS + COFFRETS PERSONNALISÉS + STOCK CROISÉ)
  // ===========================================================================
  void _triggerCartBounce() {
    _cartBounceController.forward(from: 0);
  }

  void _addToCart(Product product, {int quantity = 1, ProductShade? shade}) {
    final available = availableStockForProduct(product, cart);
    if (available <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Stock maximum atteint pour ${product.title}.'),
          ),
        );
      return;
    }

    final qtyToAdd = quantity > available ? available : quantity;
    final chosenShadeName = shade?.name ?? product.shade;
    final chosenShadeColor = shade?.color ?? product.shadeColor;

    setState(() {
      for (final item in cart) {
        if (!item.isGiftBox &&
            item.product!.id == product.id &&
            item.selectedShade == chosenShadeName) {
          item.quantity += qtyToAdd;
          return;
        }
      }
      cart.add(
        CartItem(
          product: product,
          selectedShade: chosenShadeName,
          selectedShadeColor: chosenShadeColor,
          quantity: qtyToAdd,
        ),
      );
    });
    _triggerCartBounce();
  }

  void _quickAddWithFlyAnimation(Product product, Offset sourceOffset) {
    final targetBox =
        _cartIconKey.currentContext?.findRenderObject() as RenderBox?;
    if (targetBox == null) {
      _addToCart(product);
      _showAddedToast(product.title);
      return;
    }

    final targetOffset = targetBox.localToGlobal(
      targetBox.size.center(Offset.zero),
    );

    _addToCart(product);
    launchFlyToCartAnimation(
      context: context,
      startOffset: sourceOffset,
      endOffset: targetOffset,
      imagePath: product.thumbnail,
      onArrived: _triggerCartBounce,
    );
    _showAddedToast(product.title);
  }

  void _showAddedToast(String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('$title ajouté au panier'),
        ),
      );
  }

  void _addOrUpdateGiftBox(CustomGiftBox box, {CartItem? existingItem}) {
    setState(() {
      if (existingItem != null) {
        final idx = cart.indexOf(existingItem);
        if (idx != -1) {
          cart[idx] = CartItem(giftBox: box, quantity: existingItem.quantity);
        }
      } else {
        cart.add(CartItem(giftBox: box, quantity: 1));
      }
      // Ouvre directement le panier pour voir immédiatement le coffret ajouté
      currentTab = 2;
    });
    _triggerCartBounce();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existingItem != null
                ? '${box.size.name} mis à jour dans votre panier ✨'
                : '${box.size.name} ajouté au panier ✨',
          ),
        ),
      );
  }

  void _incrementCartItem(CartItem item) {
    setState(() {
      if (item.isGiftBox) {
        if (canIncrementGiftBox(item, cart)) {
          item.quantity++;
        }
      } else {
        final available = availableStockForProduct(item.product!, cart);
        if (available > 0) {
          item.quantity++;
        }
      }
    });
  }

  void _decrementCartItem(CartItem item) {
    setState(() {
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        cart.remove(item);
      }
    });
  }

  void _removeCartItem(CartItem item) {
    setState(() {
      cart.remove(item);
    });
  }

  // ===========================================================================
  // VALIDATION DE COMMANDE AVEC RÉDUCTION, CONSOMMATION RÉCOMPENSE & CONFETTIS
  // ===========================================================================
  void _checkout() {
    final orderedItems = List<CartItem>.from(cart);
    final subtotal = cartTotal(orderedItems);
    final appliedReward = _festiveController.appliedReward;
    final discount = appliedReward?.computeDiscount(subtotal) ?? 0.0;
    final isFreeShipping =
        subtotal >= CartScreen.freeShippingThreshold ||
        (appliedReward?.grantsFreeShipping(subtotal) ?? false);
    final delivery = isFreeShipping ? 0.0 : CartScreen.shippingCost;
    final total = (subtotal - discount + delivery).clamp(0.0, 999999.0);

    showDialog<void>(
      context: context,
      builder: (_) => _OrderConfirmationDialog(
        orderedItems: orderedItems,
        totalAmount: total,
        discountAmount: discount,
        onContinueShopping: () async {
          await _festiveController.consumeAppliedRewardOnCheckout();
          if (!mounted) return;
          Navigator.pop(context);
          setState(() {
            cart.clear();
            currentTab = 0;
          });
        },
      ),
    );
  }

  // ===========================================================================
  // NAVIGATION VERS LES ÉCRANS SECONDAIRES (AVEC TRANSITIONS FLUIDES)
  // ===========================================================================
  void _applyPromoAndOpenCart(String code) {
    final subtotal = cartTotal(cart);
    final res = _festiveController.applyPromoCode(code, subtotal);
    setState(() => currentTab = 2);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(res.message)));
  }

  void _openProductDetail(Product product, {String heroTagPrefix = 'product'}) {
    Navigator.push(
      context,
      AuraPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          initialIsFavorite: _isFavorite(product.id),
          showChristmasBadge: _festiveController.isChristmasSeason,
          heroTagPrefix: heroTagPrefix,
          onToggleFavorite: () => _toggleFavorite(product.id),
          onAddToCart: (p, qty) => _addToCart(p, quantity: qty),
          onAddToCartWithShade: (p, qty, shade) =>
              _addToCart(p, quantity: qty, shade: shade),
          onCreateGiftBoxWithProduct: (p, shade) {
            Navigator.pop(context);
            _openGiftBoxBuilder(initialProduct: p, initialShade: shade);
          },
        ),
      ),
    );
  }

  void _openAdventCalendar() {
    Navigator.push(
      context,
      AuraPageRoute(
        builder: (_) => AdventCalendarScreen(
          controller: _festiveController,
          onUsePromoCode: _applyPromoAndOpenCart,
        ),
      ),
    );
  }

  void _openSpinAndWin() {
    Navigator.push(
      context,
      AuraPageRoute(
        builder: (_) => SpinWinScreen(
          controller: _festiveController,
          onUsePromoCode: _applyPromoAndOpenCart,
        ),
      ),
    );
  }

  Future<void> _openGiftBoxBuilder({
    CartItem? editingItem,
    Product? initialProduct,
    ProductShade? initialShade,
  }) async {
    final result = await Navigator.push<CustomGiftBox>(
      context,
      AuraPageRoute(
        builder: (_) => GiftBoxBuilderScreen(
          isChristmasSeason: _festiveController.isChristmasSeason,
          existingCart: cart,
          initialBox: editingItem?.giftBox,
          initialProduct: initialProduct,
          initialShade: initialShade,
        ),
      ),
    );
    if (result != null && mounted) {
      _addOrUpdateGiftBox(result, existingItem: editingItem);
    }
  }

  void _openRewards() {
    Navigator.push(
      context,
      AuraPageRoute(
        builder: (_) => RewardsScreen(
          controller: _festiveController,
          onUsePromoCode: _applyPromoAndOpenCart,
        ),
      ),
    );
  }

  void _openDemoModeSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.ivoryWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DemoModeSheet(
        controller: _festiveController,
        onReplayIntro: () => setState(() => _showChristmasIntro = true),
      ),
    );
  }

  // ===========================================================================
  // CONSTRUCTION DE L'INTERFACE PRINCIPALE
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _festiveController,
      builder: (context, _) {
        final totalItemsInCart = cartItemCount(cart);
        final isFestive = _festiveController.isChristmasSeason;
        final rewardsCount = _festiveController.availableRewardsCount;
        final titles = ['Aura Beauty', 'Mes Favoris', 'Mon Panier'];

        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: 'Mode démonstration',
                  onPressed: _openDemoModeSheet,
                  icon: Icon(
                    Icons.tune_rounded,
                    size: 21,
                    color: _festiveController.isDemoMode
                        ? AuraColors.champagneGold
                        : AuraColors.mutedText,
                  ),
                ),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (currentTab == 0) ...[
                      Icon(
                        Icons.auto_awesome,
                        size: 19,
                        color: isFestive
                            ? AuraColors.champagneGold
                            : AuraColors.deepBurgundy,
                      ),
                      const SizedBox(width: 7),
                    ],
                    Text(titles[currentTab]),
                  ],
                ),
                actions: [
                  // Bouton Son en haut pour couper ou garder la musique de Noël
                  if (isFestive)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: _festiveController.isSoundEnabled
                          ? 'Couper la musique'
                          : 'Activer la musique',
                      onPressed: _toggleSound,
                      icon: Icon(
                        _festiveController.isSoundEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        size: 21,
                        color: _festiveController.isSoundEnabled
                            ? AuraColors.deepBurgundy
                            : AuraColors.mutedText,
                      ),
                    ),

                  // Icône Christmas sapin interactive pour relancer l'animation
                  if (isFestive && currentTab == 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: TwinklingTreeButton(
                        onPressed: () {
                          setState(() => _showChristmasIntro = true);
                          _syncChristmasMusic();
                        },
                      ),
                    ),

                  // Accès rapide à "Mes récompenses"
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Mes récompenses',
                    onPressed: _openRewards,
                    icon: Badge(
                      isLabelVisible: rewardsCount > 0,
                      backgroundColor: AuraColors.champagneGold,
                      textColor: AuraColors.darkBurgundy,
                      label: Text('$rewardsCount'),
                      child: const Icon(Icons.card_giftcard_rounded, size: 21),
                    ),
                  ),

                  // Icône panier avec animation de rebond
                  if (currentTab != 2)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: AnimatedBuilder(
                        animation: _cartBounceController,
                        builder: (context, child) {
                          final t = _cartBounceController.value;
                          final scale = t == 0
                              ? 1.0
                              : 1.0 + (t < 0.5 ? t : 1 - t) * 0.45;
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: IconButton(
                          key: _cartIconKey,
                          tooltip: 'Voir le panier',
                          onPressed: () {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            setState(() => currentTab = 2);
                          },
                          icon: Badge(
                            isLabelVisible: totalItemsInCart > 0,
                            backgroundColor: AuraColors.deepBurgundy,
                            label: Text('$totalItemsInCart'),
                            child: const Icon(Icons.shopping_bag_outlined),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // IndexedStack préserve l'état et le scroll des onglets
              body: IndexedStack(
                index: currentTab,
                children: [
                  _buildShopTab(isFestive),
                  _buildFavoritesTab(isFestive),
                  CartScreen(
                    items: cart,
                    festiveController: _festiveController,
                    onIncrement: _incrementCartItem,
                    onDecrement: _decrementCartItem,
                    onRemove: _removeCartItem,
                    onEditGiftBox: (item) =>
                        _openGiftBoxBuilder(editingItem: item),
                    onCreateGiftBox: () => _openGiftBoxBuilder(),
                    onCheckout: _checkout,
                    onBrowseShop: () => setState(() => currentTab = 0),
                    onOpenRewards: _openRewards,
                  ),
                ],
              ),

              bottomNavigationBar: NavigationBar(
                selectedIndex: currentTab,
                backgroundColor: Colors.white,
                indicatorColor: const Color(0xFFF6E6EA),
                onDestinationSelected: (index) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  setState(() => currentTab = index);
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.storefront_outlined),
                    selectedIcon: AnimatedScale(
                      scale: currentTab == 0 ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.storefront,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                    label: 'Boutique',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: favoriteIds.isNotEmpty,
                      backgroundColor: AuraColors.deepBurgundy,
                      label: Text('${favoriteIds.length}'),
                      child: const Icon(Icons.favorite_outline_rounded),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: favoriteIds.isNotEmpty,
                      backgroundColor: AuraColors.deepBurgundy,
                      label: Text('${favoriteIds.length}'),
                      child: AnimatedScale(
                        scale: currentTab == 1 ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AuraColors.deepBurgundy,
                        ),
                      ),
                    ),
                    label: 'Favoris',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: totalItemsInCart > 0,
                      backgroundColor: AuraColors.deepBurgundy,
                      label: Text('$totalItemsInCart'),
                      child: const Icon(Icons.shopping_bag_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: totalItemsInCart > 0,
                      backgroundColor: AuraColors.deepBurgundy,
                      label: Text('$totalItemsInCart'),
                      child: AnimatedScale(
                        scale: currentTab == 2 ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.shopping_bag_rounded,
                          color: AuraColors.deepBurgundy,
                        ),
                      ),
                    ),
                    label: 'Panier',
                  ),
                ],
              ),
            ),

            // Overlay plein écran de l'expérience Christmas immersive
            if (_showChristmasIntro)
              Positioned.fill(
                child: ChristmasIntroOverlay(
                  soundEnabled: _festiveController.isSoundEnabled,
                  onSoundChanged: (enabled) =>
                      _festiveController.setSoundEnabled(enabled),
                  onFinished: () async {
                    await _festiveController.markIntroAsSeen();
                    if (mounted) {
                      setState(() => _showChristmasIntro = false);
                      _syncChristmasMusic();
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // ONGLET 1 : BOUTIQUE (BANNIÈRE, RECHERCHE, CATÉGORIES, MAGIE DES FÊTES, CATALOGUE)
  // ===========================================================================
  Widget _buildShopTab(bool isFestive) {
    final byCat = selectedCategory == null
        ? products
        : byCategory(products, selectedCategory!);
    final visibles = searchProducts(byCat, searchQuery);
    final lowestProduct = cheapest(products);
    final christmasProducts = products
        .where((p) => p.isChristmasEdition)
        .toList();
    final giftIdeaProducts = products.where((p) => p.isGiftIdea).toList();

    final shopList = ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        // 1. Bannière éditoriale (Christmas Edition en période festive)
        _buildEditorialBanner(isFestive, lowestProduct),

        // 2. Barre de recherche existante
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: searchController,
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Rechercher un rouge à lèvres, une palette...',
              hintStyle: const TextStyle(
                color: Color(0xFF9E8A90),
                fontSize: 13.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AuraColors.deepBurgundy,
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AuraColors.softBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AuraColors.softBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AuraColors.deepBurgundy,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // 3. Filtres horizontaux par catégorie
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            children: [
              _categoryChip('Tous', null),
              for (final cat in categories(products)) _categoryChip(cat, cat),
            ],
          ),
        ),

        // 4. Section "La magie des fêtes" (3 cartes interactives compactes et élégantes)
        _buildFestiveExperiencesSection(isFestive),

        // 5. Titre du catalogue principal + compteur
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedCategory ?? 'Nos essentiels',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              Text(
                '${visibles.length} produit${visibles.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AuraColors.mutedText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // 6. Grille du catalogue avec transition fluide au changement de catégorie
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: visibles.isEmpty
              ? _buildNoResults()
              : KeyedSubtree(
                  key: ValueKey('${selectedCategory ?? 'all'}_$searchQuery'),
                  child: _buildProductGrid(visibles, isFestive),
                ),
        ),

        // 7. Section "Les essentiels des fêtes" (pendant Noël / mode démo)
        if (isFestive && searchQuery.isEmpty && selectedCategory == null) ...[
          const SizedBox(height: 22),
          _buildHorizontalCuratedSection(
            title: 'Les essentiels des fêtes',
            subtitle: 'Glow this Christmas · Sélection limitée',
            items: christmasProducts,
            accentColor: AuraColors.deepBurgundy,
          ),
        ],

        // 8. Section "Idées cadeaux"
        if (searchQuery.isEmpty && selectedCategory == null) ...[
          const SizedBox(height: 22),
          _buildHorizontalCuratedSection(
            title: 'Idées cadeaux',
            subtitle: 'Offrez la beauté avec élégance',
            items: giftIdeaProducts,
            accentColor: AuraColors.champagneGold,
            actionLabel: 'Créer un coffret',
            onActionTap: () => _openGiftBoxBuilder(),
          ),
        ],
      ],
    );

    if (!isFestive) return shopList;

    // Effet de neige sur toute la page d'accueil uniquement (absent des fiches produits)
    return Stack(
      children: [
        shopList,
        Positioned.fill(
          child: SnowfallOverlay(
            flakeCount: 38,
            color: AuraColors.ivoryWhite,
            rimColor: AuraColors.champagneGold,
            continuous: _ambientEffectsReady,
          ),
        ),
      ],
    );
  }

  Widget _buildEditorialBanner(bool isFestive, Product? lowestProduct) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: isFestive
            ? AuraStyles.burgundyLuxuryGradient
            : AuraStyles.roseSignatureGradient,
        border: isFestive
            ? Border.all(
                color: AuraColors.champagneGold.withValues(alpha: 0.55),
              )
            : null,
        boxShadow: AuraStyles.softCardShadow(
          isFestive ? AuraColors.darkBurgundy : AuraColors.primaryRose,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isFestive
                          ? AuraColors.champagneGold.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isFestive ? 'CHRISTMAS EDITION ✨' : 'NOUVELLE COLLECTION',
                      style: TextStyle(
                        color: isFestive
                            ? AuraColors.champagneGold
                            : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isFestive
                        ? 'Sublimez vos fêtes'
                        : 'Sublimez votre\néclat naturel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isFestive
                        ? 'La magie de Noël avec Aura Beauty · dès ${lowestProduct?.formattedPrice ?? ''}'
                        : lowestProduct != null
                        ? '${products.length} essentiels beauté · dès ${lowestProduct.formattedPrice}'
                        : '${products.length} essentiels beauté',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: isFestive
                    ? Border.all(
                        color: AuraColors.champagneGold.withValues(alpha: 0.6),
                      )
                    : null,
              ),
              child: Icon(
                isFestive ? Icons.park_rounded : Icons.auto_awesome,
                color: isFestive ? AuraColors.champagneGold : Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFestiveExperiencesSection(bool isFestive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              Text(
                isFestive ? 'La magie des fêtes' : 'Expériences Aura',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.auto_awesome,
                size: 16,
                color: AuraColors.champagneGold,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 102,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (isFestive) ...[
                _ExperienceCard(
                  title: 'Calendrier de l\'Avent',
                  subtitle: '24 jours, 24 surprises',
                  icon: Icons.card_giftcard_rounded,
                  gradient: AuraStyles.burgundyLuxuryGradient,
                  accent: AuraColors.champagneGold,
                  onTap: _openAdventCalendar,
                ),
                const SizedBox(width: 10),
              ],
              _ExperienceCard(
                title: 'Spin & Win',
                subtitle: 'Tournez et gagnez',
                icon: Icons.casino_outlined,
                gradient: isFestive
                    ? AuraStyles.pineFestiveGradient
                    : AuraStyles.champagneGradient,
                accent: AuraColors.champagneGold,
                onTap: _openSpinAndWin,
              ),
              const SizedBox(width: 10),
              _ExperienceCard(
                title: 'Créez votre coffret',
                subtitle: 'Un cadeau unique, créé par vous',
                icon: Icons.redeem_rounded,
                gradient: const LinearGradient(
                  colors: [Color(0xFF9E475B), AuraColors.powderRose],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                accent: AuraColors.ivoryWhite,
                onTap: () => _openGiftBoxBuilder(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalCuratedSection({
    required String title,
    required String subtitle,
    required List<Product> items,
    required Color accentColor,
    String? actionLabel,
    VoidCallback? onActionTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: AuraColors.deepEspresso,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AuraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                TextButton(
                  onPressed: onActionTap,
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AuraColors.deepBurgundy,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final p = items[index];
              return GestureDetector(
                onTap: () => _openProductDetail(p),
                child: Container(
                  width: 146,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.35),
                    ),
                    boxShadow: AuraStyles.softCardShadow(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ProductImage(product: p, borderRadius: 12),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AuraColors.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.formattedPrice,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AuraColors.deepBurgundy,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoResults() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 46,
            color: AuraColors.powderRose,
          ),
          const SizedBox(height: 10),
          const Text(
            'Aucun produit trouvé',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {
              searchController.clear();
              setState(() {
                searchQuery = '';
                selectedCategory = null;
              });
            },
            child: const Text('Réinitialiser les filtres'),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ONGLET 2 : FAVORIS
  // ===========================================================================
  Widget _buildFavoritesTab(bool isFestive) {
    final likedProducts = [
      for (final p in products)
        if (favoriteIds.contains(p.id)) p,
    ];

    if (likedProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AuraColors.creamBeige,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_outline_rounded,
                  size: 48,
                  color: AuraColors.deepBurgundy,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Aucun coup de cœur',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AuraColors.deepEspresso,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Appuyez sur le cœur d\'un produit pour le retrouver facilement ici.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AuraColors.mutedText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => setState(() => currentTab = 0),
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Explorer la boutique'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      children: [
        _buildProductGrid(
          likedProducts,
          isFestive,
          heroTagPrefix: 'fav-product',
        ),
      ],
    );
  }

  // Grille réutilisable de 2 colonnes avec apparition progressive
  Widget _buildProductGrid(
    List<Product> list,
    bool isFestive, {
    String heroTagPrefix = 'product',
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.66,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final p = list[index];
        return StaggeredFadeSlide(
          index: index,
          child: ProductTile(
            product: p,
            isFavorite: _isFavorite(p.id),
            showChristmasBadge: isFestive,
            heroTagPrefix: heroTagPrefix,
            onTap: () => _openProductDetail(p, heroTagPrefix: heroTagPrefix),
            onToggleFavorite: () => _toggleFavorite(p.id),
            onQuickAdd: () {
              _addToCart(p);
              _showAddedToast(p.title);
            },
            onQuickAddWithPosition: (pos) => _quickAddWithFlyAnimation(p, pos),
          ),
        );
      },
    );
  }

  Widget _categoryChip(String label, String? value) {
    final isSelected = selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        backgroundColor: Colors.white,
        selectedColor: AuraColors.deepBurgundy,
        side: BorderSide(
          color: isSelected ? AuraColors.deepBurgundy : AuraColors.softBorder,
        ),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF5A484E),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => selectedCategory = value),
      ),
    );
  }
}

/// Carte interactive de la section « La magie des fêtes ».
class _ExperienceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final Color accent;
  final VoidCallback onTap;

  const _ExperienceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScaleButton(
      onTap: onTap,
      child: Container(
        width: 196,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AuraColors.champagneGold.withValues(alpha: 0.45),
          ),
          boxShadow: AuraStyles.softCardShadow(),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuraColors.ivoryWhite,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AuraColors.creamBeige.withValues(alpha: 0.92),
                      fontSize: 11,
                      height: 1.25,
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
}

/// Fenêtre de confirmation de commande avec pluie de confettis festifs
/// et récapitulatif des articles (incluant les coffrets cadeaux personnalisés).
class _OrderConfirmationDialog extends StatefulWidget {
  final List<CartItem> orderedItems;
  final double totalAmount;
  final double discountAmount;
  final VoidCallback onContinueShopping;

  const _OrderConfirmationDialog({
    required this.orderedItems,
    required this.totalAmount,
    required this.discountAmount,
    required this.onContinueShopping,
  });

  @override
  State<_OrderConfirmationDialog> createState() =>
      _OrderConfirmationDialogState();
}

class _OrderConfirmationDialogState extends State<_OrderConfirmationDialog> {
  late final ConfettiController _confetti;
  Timer? _hideConfettiTimer;
  bool _showConfetti = true;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900))
      ..play();
    _hideConfettiTimer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) {
        setState(() => _showConfetti = false);
      }
    });
  }

  @override
  void dispose() {
    _hideConfettiTimer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final giftBoxes = widget.orderedItems.where((it) => it.isGiftBox).toList();

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        AlertDialog(
          backgroundColor: AuraColors.ivoryWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: AuraColors.champagneGold),
          ),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AuraColors.deepBurgundy,
            size: 52,
          ),
          title: const Text(
            'Commande confirmée !',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Merci pour votre achat chez Aura Beauty.\n'
                  '${widget.discountAmount > 0 ? 'Économie réalisée : ${widget.discountAmount.toStringAsFixed(2)} DT.\n' : ''}'
                  'Montant total : ${widget.totalAmount.toStringAsFixed(2)} DT.\n'
                  'Votre colis beauté est en cours de préparation ✨',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5, height: 1.4),
                ),
                if (giftBoxes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  for (final boxItem in giftBoxes)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            boxItem.giftBox!.packaging.primaryColor,
                            boxItem.giftBox!.packaging.secondaryColor,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuraColors.champagneGold),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.card_giftcard_rounded,
                                size: 17,
                                color: boxItem.giftBox!.packaging.accentColor,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${boxItem.giftBox!.size.name} (×${boxItem.quantity})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color:
                                        boxItem.giftBox!.packaging.primaryColor
                                                .computeLuminance() >
                                            0.65
                                        ? AuraColors.darkBurgundy
                                        : AuraColors.ivoryWhite,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${boxItem.giftBox!.packaging.name} · Ruban ${boxItem.giftBox!.ribbon.name} · ${boxItem.giftBox!.items.length} produits',
                            style: TextStyle(
                              fontSize: 11.5,
                              color:
                                  boxItem.giftBox!.packaging.primaryColor
                                          .computeLuminance() >
                                      0.65
                                  ? AuraColors.deepEspresso
                                  : AuraColors.creamBeige,
                            ),
                          ),
                          if (boxItem.giftBox!.includeGiftCard &&
                              boxItem.giftBox!.giftMessage.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '« ${boxItem.giftBox!.giftMessage} »',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  color:
                                      boxItem.giftBox!.packaging.primaryColor
                                              .computeLuminance() >
                                          0.65
                                      ? AuraColors.darkBurgundy
                                      : AuraColors.champagneGold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: widget.onContinueShopping,
              child: const Text('Continuer mes achats'),
            ),
          ],
        ),
        if (_showConfetti)
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 24,
            gravity: 0.35,
            colors: const [
              AuraColors.champagneGold,
              AuraColors.deepBurgundy,
              AuraColors.powderRose,
              AuraColors.pineGreen,
            ],
          ),
      ],
    );
  }
}
