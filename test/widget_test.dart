import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/main.dart';

void main() {
  testWidgets('Aura Beauty : catalogue, filtres, favoris, détail et panier', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // 1. Vérifie le titre de la boutique et un produit maquillage
    expect(find.text('Aura Beauty'), findsOneWidget);
    expect(find.text('Rouge à Lèvres Velours Mat'), findsOneWidget);

    // 2. Filtre par catégorie "Yeux"
    await tester.tap(find.text('Yeux'));
    await tester.pumpAndSettle();
    expect(find.text('Palette Yeux Rose Gold'), findsOneWidget);
    expect(find.text('Rouge à Lèvres Velours Mat'), findsNothing);

    // 3. Ouvre la fiche détail et ajoute le produit aux favoris et au panier
    await tester.drag(find.byType(ListView).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Palette Yeux Rose Gold'));
    await tester.pumpAndSettle();

    expect(find.text('Teinte sélectionnée'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Ajouter ·'));
    await tester.pumpAndSettle();

    // 4. Retour à l'accueil puis ouverture de l'onglet Favoris
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Palette Yeux Rose Gold'), findsOneWidget);

    // 5. Ouverture de l'onglet Panier et validation de la commande
    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();
    expect(find.text('Valider la commande'), findsOneWidget);

    await tester.tap(find.text('Valider la commande'));
    await tester.pumpAndSettle();
    expect(find.text('Commande confirmée !'), findsOneWidget);
  });
}
