import '../models/cart_item.dart';
import '../models/product.dart';

/// Retourne uniquement les produits de la catégorie demandée.
List<Product> byCategory(List<Product> products, String category) {
  List<Product> resultat = [];
  for (final p in products) {
    if (p.category == category) {
      resultat.add(p);
    }
  }
  return resultat;
}

/// Filtre les produits selon un texte de recherche (titre, marque ou catégorie).
List<Product> searchProducts(List<Product> products, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return products;

  List<Product> resultat = [];
  for (final p in products) {
    final matchTitle = p.title.toLowerCase().contains(q);
    final matchBrand = p.brand.toLowerCase().contains(q);
    final matchCategory = p.category.toLowerCase().contains(q);
    if (matchTitle || matchBrand || matchCategory) {
      resultat.add(p);
    }
  }
  return resultat;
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
  List<String> result = [];
  for (final p in products) {
    if (!result.contains(p.category)) {
      result.add(p.category);
    }
  }
  return result;
}

/// Calcule le montant total du panier.
double cartTotal(List<CartItem> items) {
  double total = 0;
  for (final item in items) {
    total += item.totalPrice;
  }
  return total;
}

/// Compte le nombre total d'articles dans le panier.
int cartItemCount(List<CartItem> items) {
  int count = 0;
  for (final item in items) {
    count += item.quantity;
  }
  return count;
}
