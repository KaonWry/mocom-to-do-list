import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/quest.dart';

class BlockerPermissionsStatus {
  final bool hasOverlayPermission;
  final bool isAccessibilityEnabled;
  final bool canScheduleExactAlarms;

  const BlockerPermissionsStatus({
    this.hasOverlayPermission = false,
    this.isAccessibilityEnabled = false,
    this.canScheduleExactAlarms = true,
  });

  bool get isReady => hasOverlayPermission && isAccessibilityEnabled;
}

class BlockerAppInfo {
  final String packageName;
  final String appName;
  final Uint8List iconBytes;

  const BlockerAppInfo({
    required this.packageName,
    required this.appName,
    required this.iconBytes,
  });

  factory BlockerAppInfo.fromMap(Map<dynamic, dynamic> map) {
    final rawIcon = map['iconBytes'];
    return BlockerAppInfo(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
      iconBytes: rawIcon is Uint8List ? rawIcon : Uint8List(0),
    );
  }
}

class BlockerState {
  final bool isAppsLocked;
  final List<String> blockedPackages;

  const BlockerState({
    this.isAppsLocked = false,
    this.blockedPackages = const [],
  });
}

class AppBlockerService {
  static const MethodChannel _defaultChannel = MethodChannel(
    'com.kolormeledak.mocom_to_do_list/app_blocker',
  );

  final MethodChannel _channel;
  final bool? isAndroidOverride;

  const AppBlockerService({
    MethodChannel? channel,
    this.isAndroidOverride,
  }) : _channel = channel ?? _defaultChannel;

  bool get isSupported =>
      isAndroidOverride ?? (!kIsWeb && Platform.isAndroid);

  static int? earliestActiveDeadlineMillis(List<Quest> quests) {
    return earliestActiveQuest(quests)?.deadline.millisecondsSinceEpoch;
  }

  /// Quest aktif dengan tenggat paling dekat (dipakai untuk alarm & notifikasi).
  static Quest? earliestActiveQuest(List<Quest> quests) {
    Quest? earliest;
    for (final quest in quests) {
      if (quest.isDone || quest.isFailed) continue;
      if (earliest == null || quest.deadline.isBefore(earliest.deadline)) {
        earliest = quest;
      }
    }
    return earliest;
  }

  Future<BlockerPermissionsStatus> getPermissionsStatus() async {
    if (!isSupported) return const BlockerPermissionsStatus();
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getPermissionsStatus',
      );
      return BlockerPermissionsStatus(
        hasOverlayPermission: result?['hasOverlayPermission'] as bool? ?? false,
        isAccessibilityEnabled:
            result?['isAccessibilityEnabled'] as bool? ?? false,
        canScheduleExactAlarms:
            result?['canScheduleExactAlarms'] as bool? ?? true,
      );
    } on MissingPluginException {
      return const BlockerPermissionsStatus();
    }
  }

  Future<void> openOverlaySettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('openOverlaySettings');
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> openAccessibilitySettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('openAccessibilitySettings');
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> openAppInfoSettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('openAppInfoSettings');
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> openExactAlarmSettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('openExactAlarmSettings');
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<List<BlockerAppInfo>> getInstalledApps() async {
    if (!isSupported) return const [];
    try {
      final rawList = await _channel.invokeListMethod<dynamic>(
        'getInstalledApps',
      );
      if (rawList == null) return const [];
      return rawList
          .whereType<Map<dynamic, dynamic>>()
          .map(BlockerAppInfo.fromMap)
          .where((app) => app.packageName.isNotEmpty)
          .toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<List<BlockerAppInfo>> getBlockedAppsInfo() async {
    if (!isSupported) return const [];
    try {
      final rawList = await _channel.invokeListMethod<dynamic>(
        'getBlockedAppsInfo',
      );
      if (rawList == null) return const [];
      return rawList
          .whereType<Map<dynamic, dynamic>>()
          .map(BlockerAppInfo.fromMap)
          .where((app) => app.packageName.isNotEmpty)
          .toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<BlockerState> getBlockerState() async {
    if (!isSupported) return const BlockerState();
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getBlockerState',
      );
      final rawPackages = result?['blockedPackages'] as List<dynamic>? ?? [];
      return BlockerState(
        isAppsLocked: result?['isAppsLocked'] as bool? ?? false,
        blockedPackages: rawPackages.map((e) => e.toString()).toList(),
      );
    } on MissingPluginException {
      return const BlockerState();
    }
  }

  Future<void> setBlockedPackages(List<String> packages) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('setBlockedPackages', {
        'packages': packages,
      });
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> lockApps(List<String> failedQuestTitles) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('setAppsLocked', {
        'locked': true,
        'failedTitles': failedQuestTitles,
      });
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> unlockApps() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('setAppsLocked', {
        'locked': false,
        'failedTitles': const <String>[],
      });
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }

  Future<void> syncEarliestDeadline(List<Quest> quests) async {
    if (!isSupported) return;
    try {
      final earliest = earliestActiveQuest(quests);
      await _channel.invokeMethod<void>('syncEarliestDeadline', {
        'epochMillis': earliest?.deadline.millisecondsSinceEpoch,
        'title': earliest?.title ?? '',
      });
    } on MissingPluginException {
      // Ignored in non-Android test environments.
    }
  }
}
