import 'package:flutter/material.dart';
import 'package:minishop/models/product.dart';
import 'package:minishop/widgets/favorite_button.dart';
import 'package:minishop/widgets/product_image.dart';
import 'package:minishop/widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.title),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [FavoriteButton()]
      ),

      body: ListView(
        children:[
          SizedBox(
            height: 250,
            child: ProductImage(product: product),
            ),

            SizedBox(
              height: 16,
              ),
              Text(
                product.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              
            Row(children: [Text(product.formattedPrice, style: TextStyle(fontSize: 20, color: Colors.teal , fontWeight: FontWeight.bold)),
              Spacer(),
              RatingStars(rating:product.rating)],),
              
              Align(
                alignment:Alignment.centerLeft,
                child: Chip(label: Text(product.inStock? "En stock" : "Rupture de stock"), backgroundColor: product.inStock ? Colors.green[100] : Colors.red[100],),
              ),
              SizedBox(height: 16),
              Text(product.description, style: TextStyle(fontSize: 16),)

        ]
      )
      ,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Ajouter au panier'),
            onPressed: product.inStock
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.title} ajouté au panier')),
                    );
                  }
                : null,   // null : le bouton est grisé
          ),
        ),
      ),


    );
  }
}