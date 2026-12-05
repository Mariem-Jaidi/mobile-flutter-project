import 'product.dart';

/// Représente un article dans le panier : un produit et la quantité choisie.
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Prix total de cette ligne du panier (prix unitaire × quantité).
  double get totalPrice => product.price * quantity;
}
