import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocom_to_do_list/main.dart';
import 'package:mocom_to_do_list/screens/app_blocker_screen.dart';
import 'package:mocom_to_do_list/services/app_blocker_service.dart';
import 'package:mocom_to_do_list/theme/app_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAppBlockerService extends AppBlockerService {
  BlockerPermissionsStatus permissions;
  bool isAppsLocked;
  List<String> blockedPackages;
  List<BlockerAppInfo> installedApps;
  int lockCalls = 0;
  int unlockCalls = 0;
  int? lastSyncedDeadlineMillis;

  FakeAppBlockerService({
    this.permissions = const BlockerPermissionsStatus(
      hasOverlayPermission: true,
      isAccessibilityEnabled: true,
      canScheduleExactAlarms: true,
    ),
    this.isAppsLocked = false,
    List<String>? blockedPackages,
    List<BlockerAppInfo>? installedApps,
  }) : blockedPackages = blockedPackages ?? [],
       installedApps =
           installedApps ??
           [
             BlockerAppInfo(
               packageName: 'com.example.social',
               appName: 'GramScroll',
               iconBytes: Uint8List(0),
             ),
             BlockerAppInfo(
               packageName: 'com.example.video',
               appName: 'ClipTube',
               iconBytes: Uint8List(0),
             ),
           ],
       super(isAndroidOverride: true);

  @override
  Future<BlockerPermissionsStatus> getPermissionsStatus() async => permissions;

  @override
  Future<List<BlockerAppInfo>> getInstalledApps() async => installedApps;

  @override
  Future<List<BlockerAppInfo>> getBlockedAppsInfo() async {
    return installedApps
        .where((app) => blockedPackages.contains(app.packageName))
        .toList();
  }

  @override
  Future<BlockerState> getBlockerState() async {
    return BlockerState(
      isAppsLocked: isAppsLocked,
      blockedPackages: List<String>.from(blockedPackages),
    );
  }

  @override
  Future<void> setBlockedPackages(List<String> packages) async {
    if (isAppsLocked) {
      blockedPackages = {...blockedPackages, ...packages}.toList();
    } else {
      blockedPackages = List<String>.from(packages);
    }
  }

  @override
  Future<void> lockApps(List<String> failedQuestTitles) async {
    lockCalls++;
    isAppsLocked = true;
  }

  @override
  Future<void> unlockApps() async {
    unlockCalls++;
    isAppsLocked = false;
  }

  @override
  Future<void> syncEarliestDeadline(List<Quest> quests) async {
    lastSyncedDeadlineMillis = AppBlockerService.earliestActiveDeadlineMillis(
      quests,
    );
  }
}

void main() {
  test(
    'earliestActiveDeadlineMillis returns earliest deadline among active quests only',
    () {
      final now = DateTime(2026, 12, 2, 20, 0);
      final doneQuest = Quest(
        id: '1',
        title: 'Done',
        difficulty: QuestDifficulty.easy,
        deadline: now.add(const Duration(minutes: 5)),
        isDone: true,
      );
      final failedQuest = Quest(
        id: '2',
        title: 'Failed',
        difficulty: QuestDifficulty.easy,
        deadline: now.add(const Duration(minutes: 10)),
        isFailed: true,
      );
      final laterActive = Quest(
        id: '3',
        title: 'Later',
        difficulty: QuestDifficulty.medium,
        deadline: now.add(const Duration(hours: 3)),
      );
      final soonerActive = Quest(
        id: '4',
        title: 'Sooner',
        difficulty: QuestDifficulty.hard,
        deadline: now.add(const Duration(minutes: 30)),
      );

      expect(
        AppBlockerService.earliestActiveDeadlineMillis([
          doneQuest,
          failedQuest,
          laterActive,
          soonerActive,
        ]),
        soonerActive.deadline.millisecondsSinceEpoch,
      );

      expect(
        AppBlockerService.earliestActiveDeadlineMillis([doneQuest, failedQuest]),
        isNull,
      );
    },
  );

  testWidgets(
    'AppBlockerScreen lets user add ransom apps manually and blocks removal while locked',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final fakeService = FakeAppBlockerService();

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: AppBlockerScreen(blockerService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada aplikasi sandera.'), findsOneWidget);
      // All permissions granted in FakeAppBlockerService default -> shortcuts hidden
      expect(find.text('IZIN ANDROID'), findsNothing);
      expect(find.text('Display Over Other Apps'), findsNothing);
      expect(find.text('Accessibility Service'), findsNothing);

      await tester.tap(find.text('Tambah Aplikasi'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Aplikasi Sandera'), findsOneWidget);
      await tester.tap(find.text('GramScroll'));
      await tester.pumpAndSettle();

      expect(fakeService.blockedPackages, ['com.example.social']);
      expect(find.text('GramScroll'), findsOneWidget);
      expect(find.text('STATUS: SIAGA (1 SANDERA)'), findsOneWidget);

      // Simulate partial permissions: only missing permission shortcut is shown
      fakeService.permissions = const BlockerPermissionsStatus(
        hasOverlayPermission: true,
        isAccessibilityEnabled: false,
        canScheduleExactAlarms: true,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('IZIN ANDROID'), findsOneWidget);
      expect(find.text('Display Over Other Apps'), findsNothing);
      expect(find.text('Accessibility Service'), findsOneWidget);

      // Restore granted permissions and simulate active lock: removal must be prevented
      fakeService.permissions = const BlockerPermissionsStatus(
        hasOverlayPermission: true,
        isAccessibilityEnabled: true,
        canScheduleExactAlarms: true,
      );
      fakeService.isAppsLocked = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('STATUS: TERKUNCI'), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.lock).last);
      await tester.pumpAndSettle();

      expect(fakeService.blockedPackages, ['com.example.social']);
    },
  );

  testWidgets(
    'Missing deadline locks ransom apps; deleting quest keeps lock; completing quest unlocks',
    (WidgetTester tester) async {
      final now = DateTime.now();
      final storage = StorageService();
      SharedPreferences.setMockInitialValues({});
      await storage.saveQuests([
        Quest(
          id: 'expired-1',
          title: 'Overdue Task',
          difficulty: QuestDifficulty.easy,
          deadline: now.subtract(const Duration(seconds: 5)),
        ),
        Quest(
          id: 'active-1',
          title: 'Active Recovery Task',
          difficulty: QuestDifficulty.easy,
          deadline: now.add(const Duration(hours: 2)),
        ),
        Quest(
          id: 'active-2',
          title: 'Deletable Task',
          difficulty: QuestDifficulty.easy,
          deadline: now.add(const Duration(hours: 3)),
        ),
      ]);

      final fakeBlocker = FakeAppBlockerService(
        blockedPackages: ['com.example.social'],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: MainGameShell(appBlockerService: fakeBlocker),
        ),
      );
      await tester.pumpAndSettle();

      // Advance periodic 1s ticker so _checkDeadlines fires on expired-1
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(fakeBlocker.lockCalls, 1);
      expect(fakeBlocker.isAppsLocked, isTrue);
      expect(find.text('PUNISHMENT!'), findsOneWidget);
      expect(
        find.textContaining('1 aplikasi sandera telah dikunci!'),
        findsOneWidget,
      );

      await tester.tap(find.text('Terima Hukuman'));
      await tester.pumpAndSettle();

      expect(
        find.text('1 aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.'),
        findsOneWidget,
      );

      // Overdue incomplete quest MUST remain in Arena marked as TERLAMBAT and cannot be deleted
      expect(find.text('Overdue Task'), findsOneWidget);
      expect(find.text('TERLAMBAT'), findsOneWidget);
      final overdueCard = find.ancestor(
        of: find.text('Overdue Task'),
        matching: find.byType(AnimatedContainer),
      ).first;
      final overdueTrailingButton = tester.widget<IconButton>(
        find.descendant(of: overdueCard, matching: find.byType(IconButton)),
      );
      expect(overdueTrailingButton.onPressed, isNull);

      // Deleting an active quest must NOT unlock
      await tester.tap(find.byIcon(AppIcons.delete).last);
      await tester.pumpAndSettle();
      expect(fakeBlocker.unlockCalls, 0);
      expect(fakeBlocker.isAppsLocked, isTrue);

      // Completing the overdue quest itself MUST unlock and move it to History
      await tester.tap(find.bySemanticsLabel('Complete Overdue Task'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Serang!'));
      await tester.pumpAndSettle();

      expect(fakeBlocker.unlockCalls, 1);
      expect(fakeBlocker.isAppsLocked, isFalse);
      expect(find.text('Overdue Task'), findsNothing);
      expect(
        find.text('1 aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.'),
        findsNothing,
      );

      // Let the completion snackbar clear, then open Settings from the Hub rail
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Upgrade'));
      await tester.pumpAndSettle();
      expect(find.text('Level Up'), findsOneWidget);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('APLIKASI SANDERA (1)'), findsOneWidget);
      expect(find.text('Pengaturan Kunci Aplikasi'), findsOneWidget);
    },
  );
}
