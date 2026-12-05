import 'package:flutter/material.dart';
import '../data/product_data.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_tile.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// Écran principal de la boutique Aura Beauty.
/// Gère simplement les 3 onglets (Boutique, Favoris, Panier), la recherche,
/// le filtre par catégorie, les favoris et le panier avec setState.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentTab = 0; // 0: Boutique, 1: Favoris, 2: Panier
  String? selectedCategory;
  String searchQuery = '';

  final TextEditingController searchController = TextEditingController();
  final List<int> favoriteIds = [];
  final List<CartItem> cart = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // --- Gestion des favoris ---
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

  // --- Gestion du panier ---
  void _addToCart(Product product, {int quantity = 1}) {
    setState(() {
      for (final item in cart) {
        if (item.product.id == product.id) {
          final nextQty = item.quantity + quantity;
          item.quantity = nextQty > product.stock ? product.stock : nextQty;
          return;
        }
      }
      cart.add(CartItem(product: product, quantity: quantity));
    });
  }

  void _incrementCart(Product product) {
    setState(() {
      for (final item in cart) {
        if (item.product.id == product.id && item.quantity < product.stock) {
          item.quantity++;
          return;
        }
      }
    });
  }

  void _decrementCart(Product product) {
    setState(() {
      for (var i = 0; i < cart.length; i++) {
        if (cart[i].product.id == product.id) {
          if (cart[i].quantity > 1) {
            cart[i].quantity--;
          } else {
            cart.removeAt(i);
          }
          return;
        }
      }
    });
  }

  void _removeFromCart(Product product) {
    setState(() {
      cart.removeWhere((item) => item.product.id == product.id);
    });
  }

  void _checkout() {
    final subtotal = cartTotal(cart);
    final total = subtotal >= CartScreen.freeShippingThreshold
        ? subtotal
        : subtotal + CartScreen.shippingCost;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFFB84A62),
          size: 52,
        ),
        title: const Text(
          'Commande confirmée !',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Merci pour votre achat chez Aura Beauty.\n'
          'Montant total : ${total.toStringAsFixed(2)} DT.\n'
          'Votre colis beauté est en cours de préparation ✨',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                cart.clear();
                currentTab = 0;
              });
            },
            child: const Text('Continuer mes achats'),
          ),
        ],
      ),
    );
  }

  // Ouvre la page détail d'un produit
  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          initialIsFavorite: _isFavorite(product.id),
          onToggleFavorite: () => _toggleFavorite(product.id),
          onAddToCart: (p, qty) => _addToCart(p, quantity: qty),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalItemsInCart = cartItemCount(cart);
    final titles = ['Aura Beauty', 'Mes Favoris', 'Mon Panier'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentTab == 0) ...[
              const Icon(
                Icons.auto_awesome,
                size: 20,
                color: Color(0xFFB84A62),
              ),
              const SizedBox(width: 8),
            ],
            Text(titles[currentTab]),
          ],
        ),
        actions: [
          if (currentTab != 2)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                tooltip: 'Voir le panier',
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  setState(() => currentTab = 2);
                },
                icon: Badge(
                  isLabelVisible: totalItemsInCart > 0,
                  backgroundColor: const Color(0xFFB84A62),
                  label: Text('$totalItemsInCart'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
            ),
        ],
      ),

      body: _buildBody(),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF9E6EA),
        onDestinationSelected: (index) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() => currentTab = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Color(0xFFB84A62)),
            label: 'Boutique',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favoriteIds.isNotEmpty,
              backgroundColor: const Color(0xFFB84A62),
              label: Text('${favoriteIds.length}'),
              child: const Icon(Icons.favorite_outline_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: favoriteIds.isNotEmpty,
              backgroundColor: const Color(0xFFB84A62),
              label: Text('${favoriteIds.length}'),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFB84A62),
              ),
            ),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: totalItemsInCart > 0,
              backgroundColor: const Color(0xFFB84A62),
              label: Text('$totalItemsInCart'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: totalItemsInCart > 0,
              backgroundColor: const Color(0xFFB84A62),
              label: Text('$totalItemsInCart'),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: Color(0xFFB84A62),
              ),
            ),
            label: 'Panier',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (currentTab == 1) return _buildFavoritesTab();
    if (currentTab == 2) {
      return CartScreen(
        items: cart,
        onIncrement: _incrementCart,
        onDecrement: _decrementCart,
        onRemove: _removeFromCart,
        onCheckout: _checkout,
        onBrowseShop: () => setState(() => currentTab = 0),
      );
    }
    return _buildShopTab();
  }

  // --- Onglet 1 : Boutique ---
  Widget _buildShopTab() {
    // 1. Filtrer d'abord par catégorie, puis par texte recherché
    final byCat = selectedCategory == null
        ? products
        : byCategory(products, selectedCategory!);
    final visibles = searchProducts(byCat, searchQuery);
    final lowestProduct = cheapest(products);

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        // Bannière éditoriale maquillage
        Container(
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFFB84A62), Color(0xFFD98899)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB84A62).withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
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
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'NOUVELLE COLLECTION',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sublimez votre\néclat naturel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lowestProduct != null
                          ? '${products.length} essentiels beauté · dès ${lowestProduct.formattedPrice}'
                          : '${products.length} essentiels beauté',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),
        ),

        // Barre de recherche
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: searchController,
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Rechercher un rouge à lèvres, une palette...',
              hintStyle: const TextStyle(
                color: Color(0xFF9E8A90),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFFB84A62),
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
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFF3E1E5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFF3E1E5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFB84A62),
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Filtre horizontal par catégories (ChoiceChip)
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              _categoryChip('Tous', null),
              for (final cat in categories(products)) _categoryChip(cat, cat),
            ],
          ),
        ),

        // Titre de section + compteur de résultats
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedCategory ?? 'Nos essentiels',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B1E22),
                ),
              ),
              Text(
                '${visibles.length} produit${visibles.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF7D666C),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Grille des produits (ou message si aucun résultat)
        if (visibles.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 46,
                  color: Color(0xFFB5838D),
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
          )
        else
          _buildProductGrid(visibles),
      ],
    );
  }

  // --- Onglet 2 : Favoris ---
  Widget _buildFavoritesTab() {
    final List<Product> likedProducts = [];
    for (final p in products) {
      if (favoriteIds.contains(p.id)) {
        likedProducts.add(p);
      }
    }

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
                  color: Color(0xFFF9E6EA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_outline_rounded,
                  size: 48,
                  color: Color(0xFFB84A62),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Aucun coup de cœur',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B1E22),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Appuyez sur le cœur d\'un produit pour le retrouver facilement ici.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF7D666C),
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
      children: [_buildProductGrid(likedProducts)],
    );
  }

  // Grille réutilisable de 2 colonnes pour la boutique et les favoris
  Widget _buildProductGrid(List<Product> list) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220, // 2 colonnes sur mobile, 3-4 sur grand écran
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.66,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final p = list[index];
        return ProductTile(
          product: p,
          isFavorite: _isFavorite(p.id),
          onTap: () => _openProductDetail(p),
          onToggleFavorite: () => _toggleFavorite(p.id),
          onQuickAdd: () {
            _addToCart(p);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 2),
                  content: Text('${p.title} ajouté au panier'),
                ),
              );
          },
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
        selectedColor: const Color(0xFFB84A62),
        side: BorderSide(
          color: isSelected
              ? const Color(0xFFB84A62)
              : const Color(0xFFF3E1E5),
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
