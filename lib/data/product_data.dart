import 'package:flutter/material.dart';
import '../models/product.dart';

/// Catalogue statique de produits de maquillage de la boutique Aura Beauty.
final List<Product> products = [
  const Product(
    id: 1,
    title: 'Rouge à Lèvres Velours Mat',
    brand: 'Velvet Paris',
    description:
        'Un rouge à lèvres ultra-pigmenté au fini mat velouté. Enrichi en huile de jojoba pour un confort longue tenue de 12 heures sans dessécher les lèvres.',
    category: 'Lèvres',
    price: 45.00,
    rating: 4.8,
    stock: 15,
    thumbnail: 'assets/images/lipstick.jpg',
    shade: 'Rouge Framboise #04',
    shadeColor: Color(0xFFB52B4C),
    isNew: true,
  ),
  const Product(
    id: 2,
    title: 'Gloss Cristal Repulpant',
    brand: 'Aura Beauty',
    description:
        'Brillance effet miroir et texture légère non collante. Sa formule enrichie en acide hyaluronique hydrate et galbe naturellement les lèvres.',
    category: 'Lèvres',
    price: 32.50,
    rating: 4.6,
    stock: 22,
    thumbnail: 'assets/images/gloss.jpg',
    shade: 'Rose Nude #02',
    shadeColor: Color(0xFFE6A5B0),
  ),
  const Product(
    id: 3,
    title: 'Palette Yeux Rose Gold',
    brand: 'Lumina',
    description:
        '12 teintes harmonieuses mates et nacrées aux tons champagne, rose poudré et brun chaud. Faciles à estomper pour un maquillage de jour comme de soirée.',
    category: 'Yeux',
    price: 115.00,
    rating: 4.9,
    stock: 8,
    thumbnail: 'assets/images/palette.jpg',
    shade: '12 Teintes Chaudes',
    shadeColor: Color(0xFFD69A87),
    isNew: true,
  ),
  const Product(
    id: 4,
    title: 'Mascara Volume Intense',
    brand: 'Velvet Paris',
    description:
        'Sa brosse courbée enrobe chaque cil dès la racine pour un volume spectaculaire et une longueur immédiate, sans paquets et sans bavures.',
    category: 'Yeux',
    price: 54.00,
    rating: 4.5,
    stock: 18,
    thumbnail: 'assets/images/mascara.jpg',
    shade: 'Noir Profond',
    shadeColor: Color(0xFF231F20),
  ),
  const Product(
    id: 5,
    title: 'Fond de Teint Éclat Soyeux',
    brand: 'Nude Studio',
    description:
        'Couvrance modulable moyenne à haute avec un fini lumineux naturel. Lisse le grain de peau, hydrate et résiste à la chaleur toute la journée.',
    category: 'Teint',
    price: 89.00,
    rating: 4.7,
    stock: 10,
    thumbnail: 'assets/images/foundation.jpg',
    shade: 'Beige Doré #03',
    shadeColor: Color(0xFFD8AE88),
  ),
  const Product(
    id: 6,
    title: 'Blush Crème Pêche Rosée',
    brand: 'Aura Beauty',
    description:
        'Texture crème-poudre fondante qui donne un effet bonne mine frais et naturel en un seul geste. S\'applique au doigt ou au pinceau.',
    category: 'Teint',
    price: 48.00,
    rating: null, // exemple de produit pas encore noté
    stock: 14,
    thumbnail: 'assets/images/blush.jpg',
    shade: 'Pêche Douce',
    shadeColor: Color(0xFFF29B8F),
    isNew: true,
  ),
  const Product(
    id: 7,
    title: 'Illuminateur Or Champagne',
    brand: 'Lumina',
    description:
        'Poudre illuminatrice soyeuse aux micro-nacres fines pour capturer la lumière sur les pommettes, l\'arcade sourcilière et le coin interne de l\'œil.',
    category: 'Teint',
    price: 62.00,
    rating: 4.4,
    stock: 0, // exemple de produit en rupture de stock
    thumbnail: 'assets/images/highlighter.jpg',
    shade: 'Champagne Glow',
    shadeColor: Color(0xFFEBD0A7),
  ),
  const Product(
    id: 8,
    title: 'Coffret Pinceaux Prestige',
    brand: 'Nude Studio',
    description:
        'Ensemble de 5 pinceaux essentiels (teint, blush, yeux et estompage) en fibres synthétiques ultra-douces, vegan et cruelty-free.',
    category: 'Accessoires',
    price: 75.00,
    rating: 4.8,
    stock: 12,
    thumbnail: 'assets/images/brushes.jpg',
    shade: 'Édition Or Rose',
    shadeColor: Color(0xFFDCA9A6),
  ),
];
