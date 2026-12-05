import 'package:flutter/material.dart';
import 'package:minishop/data/product_data.dart';
import 'package:minishop/screens/product_detail_screen.dart';
import '../utils/catalog_utils.dart';
import '../models/product.dart';
import '../widgets/product_tile.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedCategory ;
  
Widget _chip(String label, String? value) {
  return Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selectedCategory == value,
      onSelected: (_) => setState(() => selectedCategory = value),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    final c = selectedCategory;
    final visibles = c == null ? products : byCategory(products, c);
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('MiniShop'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.shopping_cart)),
        ],
      ),
      body: Column(
        children: [
SizedBox(
height: 56,
child: ListView(
  scrollDirection: Axis.horizontal,
  padding:  EdgeInsets.symmetric(horizontal: 12,vertical: 8),
  children: [
    _chip('Tous', null),
    for(final cat in categories(products)) _chip(cat, cat)
  ],
),
),

          Expanded(
            child: GridView.builder(
              
              
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                
                
                crossAxisCount: 2, // nombre de colone
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7 // largeur / hauteur
                
                ),
              
              itemCount: visibles.length ,
               itemBuilder: (context,index){
                final p = visibles[index];
                return ProductTile(product: p, onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(product: p),
    ),
  );

                });
               }),
          ),
        ],
      ),
    );
  }}