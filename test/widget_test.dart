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
}
