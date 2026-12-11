import '../models/cart_item.dart';
import '../models/product.dart';

/// Retourne uniquement les produits de la catégorie demandée.
List<Product> byCategory(List<Product> products, String category) {
  return [
    for (final p in products)
      if (p.category == category) p,
  ];
}

/// Filtre les produits selon un texte de recherche (titre, marque ou catégorie).
List<Product> searchProducts(List<Product> products, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return products;

  return [
    for (final p in products)
      if (p.title.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q))
        p,
  ];
}

/// Calcule le prix moyen d'une liste de produits.
double averagePrice(List<Product> products) {
  if (products.isEmpty) return 0;
  double total = 0;
  for (final p in products) {
    total += p.price;
  }
  return total / products.length;
}

/// Retourne le produit le moins cher de la liste (ou null si vide).
Product? cheapest(List<Product> products) {
  if (products.isEmpty) return null;
  Product result = products[0];
  for (final p in products) {
    if (p.price < result.price) {
      result = p;
    }
  }
  return result;
}

/// Extrait la liste des catégories uniques sans doublons.
List<String> categories(List<Product> products) {
  final result = <String>[];
  for (final p in products) {
    if (!result.contains(p.category)) {
      result.add(p.category);
    }
  }
  return result;
}

/// Calcule le montant total du panier (produits unitaires + coffrets personnalisés).
double cartTotal(List<CartItem> items) {
  double total = 0;
  for (final item in items) {
    total += item.totalPrice;
  }
  return total;
}

/// Compte le nombre total d'articles dans le panier (chaque coffret compte comme 1 article × quantité).
int cartItemCount(List<CartItem> items) {
  int count = 0;
  for (final item in items) {
    count += item.quantity;
  }
  return count;
}

/// Calcule la quantité totale déjà réservée dans le panier pour un produit donné,
/// en incluant à la fois les produits unitaires et les produits contenus dans les coffrets.
/// [excludingGiftBoxId] permet d'exclure un coffret en cours d'édition.
int reservedStockForProduct(
  List<CartItem> items,
  int productId, {
  String? excludingGiftBoxId,
}) {
  int reserved = 0;
  for (final item in items) {
    if (item.isGiftBox) {
      if (excludingGiftBoxId != null &&
          item.giftBox!.id == excludingGiftBoxId) {
        continue;
      }
      final countInBox = item.giftBox!.productCounts[productId] ?? 0;
      reserved += countInBox * item.quantity;
    } else if (item.product!.id == productId) {
      reserved += item.quantity;
    }
  }
  return reserved;
}

/// Retourne le stock encore disponible pour [product] compte tenu du panier actuel.
int availableStockForProduct(
  Product product,
  List<CartItem> items, {
  String? excludingGiftBoxId,
}) {
  final reserved = reservedStockForProduct(
    items,
    product.id,
    excludingGiftBoxId: excludingGiftBoxId,
  );
  final remaining = product.stock - reserved;
  return remaining < 0 ? 0 : remaining;
}

/// Vérifie si l'on peut ajouter +1 unité d'un coffret donné en respectant
/// le stock de chaque produit composant le coffret.
bool canIncrementGiftBox(CartItem giftBoxItem, List<CartItem> items) {
  final box = giftBoxItem.giftBox;
  if (box == null) return false;
  for (final entry in box.productCounts.entries) {
    final productId = entry.key;
    final neededPerBox = entry.value;
    final sampleProduct = box.items
        .firstWhere((it) => it.product.id == productId)
        .product;
    final available = availableStockForProduct(sampleProduct, items);
    if (available < neededPerBox) {
      return false;
    }
  }
  return true;
}
