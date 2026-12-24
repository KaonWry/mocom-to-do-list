import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mocom_to_do_list/main.dart';
import 'package:mocom_to_do_list/theme/animations.dart';
import 'package:mocom_to_do_list/theme/app_icons.dart';

void main() {
  testWidgets(
    'ChronoQuest loads the Battle Arena with stage, quests and boss weakness',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const QuestRouletteApp());
      await tester.pumpAndSettle();

      expect(find.text('Stage 1: Misty Lake'), findsOneWidget);
      expect(find.text('Active Quests'), findsOneWidget);
      expect(find.text('Morning Hydration & Stretch'), findsOneWidget);
      expect(find.text('2x Easy Hit'), findsOneWidget);
      expect(find.text('Misty Slime'), findsOneWidget);
      expect(find.textContaining('LP'), findsNothing);
      // 4 default quests on the board
      expect(find.text('4'), findsWidgets);
    },
  );

  testWidgets('Add button opens the centered Add Quest dialog and saves a new quest', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const QuestRouletteApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Quest Baru'), findsOneWidget);
    expect(find.text('Simpan Quest'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Test Centered Quest');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Quest'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Quest Baru'), findsNothing);
    expect(find.text('Test Centered Quest'), findsOneWidget);
    // Quest count badge is now 5
    expect(find.text('5'), findsWidgets);
  });

  testWidgets(
    'Crit roulette locks a target, disables while critted, and is limited to 2 rolls per boss',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      // Tall view so all 4 quest cards are built and the random crit target
      // is always visible in the list.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const QuestRouletteApp());
      await tester.pumpAndSettle();

      Finder critPill(String label) => find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate((widget) => widget is Pressable),
      );
      bool pillEnabled(String label) {
        return tester.widget<Pressable>(critPill(label)).onTap != null;
      }

      expect(find.text('Crit 2/2 Roll'), findsOneWidget);
      expect(pillEnabled('Crit 2/2 Roll'), isTrue);

      // 1st Crit Roll
      await tester.tap(find.text('Crit 2/2 Roll'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Crit Locked'), findsOneWidget);
      expect(pillEnabled('Crit Locked'), isFalse);
      expect(find.text('CRIT 1.5x'), findsOneWidget);

      // Delete all active quests (including the critted one)
      while (find.byIcon(AppIcons.delete).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(AppIcons.delete).first);
        await tester.pumpAndSettle();
      }

      // 1/2 roll remains and no target is locked -> enabled again
      expect(find.text('Crit 1/2 Roll'), findsOneWidget);
      expect(pillEnabled('Crit 1/2 Roll'), isTrue);

      // Add a new quest so we can roll a 2nd time
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Second Roll Quest');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Quest'));
      await tester.pumpAndSettle();

      // 2nd Crit Roll (with 1 active quest it locks immediately)
      await tester.tap(find.text('Crit 1/2 Roll'));
      await tester.pumpAndSettle();
      expect(find.text('Crit Locked'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.delete).first);
      await tester.pumpAndSettle();

      // No rolls remain for this boss fight
      expect(find.text('Crit 0/2 Roll'), findsOneWidget);
      expect(pillEnabled('Crit 0/2 Roll'), isFalse);
    },
  );

  testWidgets('Inventory uses a bought potion and Shop puts new buys into Inventory', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageService.gameStateKey: jsonEncode(
        const GameStateData(gold: 200, ragePotions: 1).toMap(),
      ),
    });
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const QuestRouletteApp());
    await tester.pumpAndSettle();

    // Arena header Inventory button opens the inventory, not the shop.
    await tester.tap(find.byTooltip('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Inventory'), findsWidgets);
    expect(find.text('Rage Potion'), findsOneWidget);
    expect(find.text('Adventurer Shop'), findsNothing);

    await tester.tap(find.text('Use').first);
    await tester.pumpAndSettle();
    // The only potion was used, so the inventory now shows the empty state.
    expect(find.text('0 item'), findsOneWidget);
    expect(find.text('Inventory kosong'), findsOneWidget);

    // Close the sheet and open the Hub -> Shop.
    Navigator.of(tester.element(find.text('Inventory').last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Upgrade'));
    await tester.pumpAndSettle();
    expect(find.text('Level Up'), findsOneWidget);
    expect(find.text('Mossweave Tunic'), findsNothing);
    expect(find.byTooltip('Armor Upgrades'), findsNothing);

    await tester.tap(find.byTooltip('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Adventurer Shop'), findsOneWidget);
    final buyButton = find.text('Buy').first;
    await tester.ensureVisible(buyButton);
    await tester.pumpAndSettle();
    await tester.tap(buyButton);
    await tester.pumpAndSettle();
    expect(find.text('Owned: 1'), findsWidgets);
  });

  testWidgets('Sage avatar can be customized and is saved', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const QuestRouletteApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Sage AI'));
    await tester.pumpAndSettle();
    expect(find.text('Sage’s Wisdom'), findsOneWidget);
    expect(find.text('Sage: Tactical Owl'), findsOneWidget);

    await tester.tap(find.byTooltip('Ember Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Sage: Ember Guide'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString(StorageService.gameStateKey)!)
        as Map<String, dynamic>;
    expect(saved['sageAvatar'], 'flame');
  });

  testWidgets('Arena, Hub, Inventory and Sage fit a 390x884 phone without errors', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageService.gameStateKey: jsonEncode(
        const GameStateData(
          gold: 300,
          ragePotions: 1,
          wisdomElixirs: 2,
          meteorScrolls: 1,
        ).toMap(),
      ),
    });
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const QuestRouletteApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Inventory sheet from the Arena header.
    await tester.tap(find.byTooltip('Inventory'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Use').last); // Meteor Scroll
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.text('Inventory').last)).pop();
    await tester.pumpAndSettle();

    // Hub -> Shop.
    await tester.tap(find.byTooltip('Upgrade'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Shop'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.text('Adventurer Shop'))).pop();
    await tester.pumpAndSettle();

    // Back to Arena -> Sage.
    await tester.tap(find.byTooltip('Active Quests & Battle'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sage AI'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('System back returns from Hub, nested sheets, and Sage to Arena', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const QuestRouletteApp());
    await tester.pumpAndSettle();
    expect(find.text('Active Quests'), findsOneWidget);

    // Arena -> Upgrade Hub -> Shop sheet -> back closes sheet -> back returns to Arena.
    await tester.tap(find.byTooltip('Upgrade'));
    await tester.pumpAndSettle();
    expect(find.text('Level Up'), findsOneWidget);

    await tester.tap(find.byTooltip('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Adventurer Shop'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Adventurer Shop'), findsNothing);
    expect(find.text('Level Up'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Level Up'), findsNothing);
    expect(find.text('Active Quests'), findsOneWidget);

    // Arena -> Sage AI -> back returns to Arena.
    await tester.tap(find.byTooltip('Sage AI'));
    await tester.pumpAndSettle();
    expect(find.text('Sage’s Wisdom'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sage’s Wisdom'), findsNothing);
    expect(find.text('Active Quests'), findsOneWidget);
  });
}
