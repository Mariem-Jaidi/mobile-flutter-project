import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/data/festive_data.dart';
import 'package:minishop/data/product_data.dart';
import 'package:minishop/models/advent_day.dart';
import 'package:minishop/models/cart_item.dart';
import 'package:minishop/models/gift_box.dart';
import 'package:minishop/models/reward.dart';
import 'package:minishop/screens/advent_calendar_screen.dart';
import 'package:minishop/screens/gift_box_builder_screen.dart';
import 'package:minishop/screens/home_screen.dart';
import 'package:minishop/screens/spin_win_screen.dart';
import 'package:minishop/services/festive_controller.dart';
import 'package:minishop/theme/aura_theme.dart';
import 'package:minishop/utils/catalog_utils.dart';
import 'package:minishop/widgets/snowfall_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FestiveController — Saison, Intro, Préférences & Mode Démo', () {
    test(
      'Saison Noël active du 1er au 31 décembre et désactivée en juillet',
      () async {
        SharedPreferences.setMockInitialValues({});

        final decemberCtrl = FestiveController(
          clock: () => DateTime(2026, 12, 11, 14, 0),
        );
        await decemberCtrl.init();
        expect(decemberCtrl.isChristmasSeason, isTrue);
        expect(decemberCtrl.shouldAutoShowIntro, isTrue);

        // Après affichage, l'intro ne se répète plus la même année
        await decemberCtrl.markIntroAsSeen();
        expect(decemberCtrl.shouldAutoShowIntro, isFalse);

        // Persistance après redémarrage
        final restarted = FestiveController(
          clock: () => DateTime(2026, 12, 12, 10, 0),
        );
        await restarted.init();
        expect(restarted.shouldAutoShowIntro, isFalse);

        // Hors décembre : désactivé sauf en mode démo
        final julyCtrl = FestiveController(
          clock: () => DateTime(2026, 7, 15, 10, 0),
        );
        await julyCtrl.init();
        expect(julyCtrl.isChristmasSeason, isFalse);

        await julyCtrl.setForceChristmasSeason(true);
        expect(julyCtrl.isChristmasSeason, isTrue);
      },
    );

    test('Persistance des préférences sonores', () async {
      SharedPreferences.setMockInitialValues({});

      final ctrl = FestiveController(clock: () => DateTime(2026, 12, 11));
      await ctrl.init();
      expect(ctrl.isSoundEnabled, isTrue);

      await ctrl.setSoundEnabled(false);
      expect(ctrl.isSoundEnabled, isFalse);

      final reloaded = FestiveController(clock: () => DateTime(2026, 12, 11));
      await reloaded.init();
      expect(reloaded.isSoundEnabled, isFalse);
    });
  });

  group(
    'Calendrier de l\'Avent — 4 états, persistance et renouvellement annuel',
    () {
      test('Vérifie verrouillage, disponibilité, ouverture unique, expiration et renouvellement', () async {
        SharedPreferences.setMockInitialValues({});

        final ctrl = FestiveController(
          clock: () => DateTime(2026, 12, 10, 12, 0),
        );
        await ctrl.init();

        expect(ctrl.statusForAdventDay(9), AdventDayStatus.expired);
        expect(ctrl.statusForAdventDay(10), AdventDayStatus.available);
        expect(ctrl.statusForAdventDay(11), AdventDayStatus.locked);

        // Impossible d'ouvrir une case future ou expirée
        expect(await ctrl.openAdventDay(11), isNull);
        expect(await ctrl.openAdventDay(9), isNull);

        // Ouverture de la case du jour
        final reward = await ctrl.openAdventDay(10);
        expect(reward, isNotNull);
        expect(ctrl.statusForAdventDay(10), AdventDayStatus.opened);
        expect(ctrl.openedAdventCount, 1);

        // Impossible d'ouvrir deux fois la même case
        expect(await ctrl.openAdventDay(10), isNull);

        // Sauvegardé après redémarrage dans la même année
        final sameYearReload = FestiveController(
          clock: () => DateTime(2026, 12, 10, 18, 0),
        );
        await sameYearReload.init();
        expect(sameYearReload.statusForAdventDay(10), AdventDayStatus.opened);
        expect(sameYearReload.rewards.length, 1);

        // Renouvelé automatiquement l'année suivante
        final nextYearCtrl = FestiveController(
          clock: () => DateTime(2027, 12, 10, 9, 0),
        );
        await nextYearCtrl.init();
        expect(nextYearCtrl.openedAdventCount, 0);
        expect(nextYearCtrl.statusForAdventDay(10), AdventDayStatus.available);
      });
    },
  );

  group('Spin & Win & Système centralisé de récompenses / codes promo', () {
    test('Limite 1 participation/jour persistée + application et consommation du code promo', () async {
      SharedPreferences.setMockInitialValues({});

      final ctrl = FestiveController(
        clock: () => DateTime(2026, 12, 11, 15, 0),
        random: Random(7),
      );
      await ctrl.init();

      expect(ctrl.canSpinToday, isTrue);
      final segIndex = ctrl.pickWeightedSegmentIndex();
      expect(
        segIndex,
        inInclusiveRange(0, FestiveData.spinSegments.length - 1),
      );

      // Enregistre un gain de type pourcentage (segment 0 = -5%)
      final won = await ctrl.recordSpinWin(0);
      expect(ctrl.canSpinToday, isFalse);
      expect(won.hasPromoCode, isTrue);

      // Persiste après redémarrage le même jour
      final restartedSameDay = FestiveController(
        clock: () => DateTime(2026, 12, 11, 20, 0),
      );
      await restartedSameDay.init();
      expect(restartedSameDay.canSpinToday, isFalse);

      // Code invalide refusé
      final bad = restartedSameDay.applyPromoCode('INVALIDE', 100);
      expect(bad.isValid, isFalse);

      // Code valide appliqué
      final ok = restartedSameDay.applyPromoCode(won.promoCode!, 100);
      expect(ok.isValid, isTrue);
      expect(restartedSameDay.appliedReward?.id, won.id);
      expect(
        restartedSameDay.appliedReward!.computeDiscount(100),
        closeTo(5.0, 0.01),
      );

      // Avant confirmation, la récompense reste disponible (non consommée)
      expect(restartedSameDay.rewards.first.status, RewardStatus.available);

      // Consommée définitivement après confirmation de commande
      await restartedSameDay.consumeAppliedRewardOnCheckout();
      expect(restartedSameDay.appliedReward, isNull);
      expect(restartedSameDay.rewards.first.status, RewardStatus.used);

      // Impossible de réutiliser un code déjà consommé
      final reused = restartedSameDay.applyPromoCode(won.promoCode!, 100);
      expect(reused.isValid, isFalse);
    });
  });

  group(
    'Coffrets cadeaux personnalisés — Prix et gestion croisée des stocks',
    () {
      test('Calcul du prix du coffret et vérification des stocks sans double comptage', () {
        final lipstick = products[0]; // 45 DT, stock 15
        final palette = products[2]; // 115 DT, stock 8
        final glamSize =
            FestiveData.giftBoxSizes[1]; // emballage 12 DT, remise -5%

        final box = CustomGiftBox(
          id: 'box_test_1',
          size: glamSize,
          items: [
            GiftBoxItem(product: lipstick, selectedShade: lipstick.shade),
            GiftBoxItem(product: palette, selectedShade: palette.shade),
            GiftBoxItem(product: palette, selectedShade: palette.shade),
            GiftBoxItem(product: lipstick, selectedShade: lipstick.shade),
          ],
          packaging: FestiveData.giftBoxPackagings.first,
          ribbon: FestiveData.giftBoxRibbons.first,
        );

        // Produits : 45 + 115 + 115 + 45 = 320 DT
        // Remise 5% : 16 DT
        // Emballage : 12 DT
        // Total : 320 + 12 - 16 = 316 DT
        expect(box.productsTotal, closeTo(320.0, 0.01));
        expect(box.bundleDiscount, closeTo(16.0, 0.01));
        expect(box.totalPrice, closeTo(316.0, 0.01));

        // Panier contenant 5 palettes unitaires + 1 coffret (2 palettes) = 7 palettes réservées sur 8
        final cart = [
          CartItem(product: palette, quantity: 5),
          CartItem(giftBox: box, quantity: 1),
        ];

        expect(reservedStockForProduct(cart, palette.id), 7);
        expect(availableStockForProduct(palette, cart), 1);

        // Impossible d'incrémenter le coffret car il faudrait 2 palettes supplémentaires (il n'en reste qu'1)
        expect(canIncrementGiftBox(cart[1], cart), isFalse);
      });
    },
  );

  group('Tests Widget — Intro Noël, Calendrier, Spin & Win et Coffret', () {
    testWidgets(
      'Intro Christmas auto-ouverte en décembre, son et bouton Passer',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        final controller = FestiveController(
          clock: () => DateTime(2026, 12, 11, 14, 0),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAuraTheme(),
            home: HomeScreen(festiveController: controller),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // L'animation Christmas est affichée avec les boutons Passer & Son
        expect(find.text('Merry Christmas'), findsOneWidget);
        expect(find.text('Passer'), findsOneWidget);

        // Bascule le son
        await tester.tap(find.text('Son activé'));
        await tester.pump();
        expect(controller.isSoundEnabled, isFalse);

        // Clique sur Passer pour rejoindre la boutique
        await tester.tap(find.text('Passer'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Merry Christmas'), findsNothing);
        expect(find.text('Aura Beauty'), findsOneWidget);
        expect(find.text('La magie des fêtes'), findsOneWidget);

        // Effet neige actif sur la page d'accueil + icône son en haut pour réactiver
        expect(find.byType(SnowfallOverlay), findsOneWidget);
        expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.volume_off_rounded));
        await tester.pump();
        expect(controller.isSoundEnabled, isTrue);
        expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      },
    );

    testWidgets('Calendrier de l\'Avent : ouverture de la case du jour', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final controller = FestiveController(
        clock: () => DateTime(2026, 12, 3, 10, 0),
      );
      await controller.init();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAuraTheme(),
          home: AdventCalendarScreen(controller: controller),
        ),
      );
      await tester.pump();

      expect(find.text('24 jours, 24 surprises'), findsOneWidget);
      expect(find.text('0 cadeau découvert sur 24'), findsOneWidget);

      // Ouvre la case 3 (disponible)
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 400));

      expect(controller.openedAdventCount, 1);
      expect(find.text('SURPRISE DU 3 DÉCEMBRE'), findsOneWidget);
      expect(find.text('Continuer mes achats'), findsOneWidget);
    });

    testWidgets('Spin & Win : affichage roue et rotation complète', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final controller = FestiveController(
        clock: () => DateTime(2026, 12, 11, 10, 0),
        random: Random(1),
      );
      await controller.init();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAuraTheme(),
          home: SpinWinScreen(controller: controller),
        ),
      );
      await tester.pump();

      expect(
        find.text('Tournez la roue et découvrez votre surprise'),
        findsOneWidget,
      );
      expect(controller.canSpinToday, isTrue);

      await tester.tap(find.text('Tourner'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 4700));
      await tester.pump(const Duration(milliseconds: 400));

      expect(controller.canSpinToday, isFalse);
      expect(controller.rewards.length, 1);
    });

    testWidgets('Parcours Coffret Cadeau : 4 étapes jusqu\'au récapitulatif', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAuraTheme(),
          home: const GiftBoxBuilderScreen(
            isChristmasSeason: true,
            existingCart: [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Étape 1 : choisir Mini Beauty Box (2 à 3 produits)
      await tester.tap(find.text('Mini Beauty Box'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Étape 2 : ajouter 2 produits
      expect(find.text('0/3 produits sélectionnés'), findsOneWidget);
      await tester.tap(find.text('Ajouter').first);
      await tester.pumpAndSettle();
      // Choisir première teinte dans la bottom sheet
      await tester.tap(find.text('Rouge Framboise #04'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajouter').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rose Nude #02'));
      await tester.pumpAndSettle();

      expect(find.text('2/3 produits sélectionnés'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Étape 3 : Personnalisation
      expect(find.text('Style d\'emballage'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Étape 4 : Récapitulatif
      expect(find.text('Montant total du coffret'), findsOneWidget);
      expect(find.text('Ajouter mon coffret au panier'), findsOneWidget);
    });
  });
}
