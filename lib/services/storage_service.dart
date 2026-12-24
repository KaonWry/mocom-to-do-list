import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quest.dart';

class GameStateData {
  final int playerLevel;
  final int playerXp;
  final int gold;
  final int gems;
  final int bossLevel;
  final int bossCurrentHp;
  final int bossMaxHp;
  final int weaponLevel;
  final int bonusWeaponDamage;
  final bool isRageActive;
  final bool isWisdomActive;
  final String? lockedQuestId;
  final int critRollsUsed;
  final int totalDamageDealt;
  final int ragePotions;
  final int wisdomElixirs;
  final int meteorScrolls;
  final String sageAvatar;

  const GameStateData({
    this.playerLevel = 1,
    this.playerXp = 0,
    this.gold = 50,
    this.gems = 0,
    this.bossLevel = 1,
    this.bossCurrentHp = 100,
    this.bossMaxHp = 100,
    this.weaponLevel = 0,
    this.bonusWeaponDamage = 0,
    this.isRageActive = false,
    this.isWisdomActive = false,
    this.lockedQuestId,
    this.critRollsUsed = 0,
    this.totalDamageDealt = 0,
    this.ragePotions = 0,
    this.wisdomElixirs = 0,
    this.meteorScrolls = 0,
    this.sageAvatar = 'owl',
  });

  Map<String, dynamic> toMap() {
    return {
      'playerLevel': playerLevel,
      'playerXp': playerXp,
      'gold': gold,
      'gems': gems,
      'bossLevel': bossLevel,
      'bossCurrentHp': bossCurrentHp,
      'bossMaxHp': bossMaxHp,
      'weaponLevel': weaponLevel,
      'bonusWeaponDamage': bonusWeaponDamage,
      'isRageActive': isRageActive,
      'isWisdomActive': isWisdomActive,
      'lockedQuestId': lockedQuestId,
      'critRollsUsed': critRollsUsed,
      'totalDamageDealt': totalDamageDealt,
      'ragePotions': ragePotions,
      'wisdomElixirs': wisdomElixirs,
      'meteorScrolls': meteorScrolls,
      'sageAvatar': sageAvatar,
    };
  }

  factory GameStateData.fromMap(Map<String, dynamic> map) {
    final bossLevel = map['bossLevel'] as int? ?? 1;
    final defaultBossMaxHp = 100 + (bossLevel - 1) * 40;
    return GameStateData(
      playerLevel: map['playerLevel'] as int? ?? 1,
      playerXp: map['playerXp'] as int? ?? 0,
      gold: map['gold'] as int? ?? 50,
      gems: map['gems'] as int? ?? 0,
      bossLevel: bossLevel,
      bossCurrentHp: map['bossCurrentHp'] as int? ?? defaultBossMaxHp,
      bossMaxHp: map['bossMaxHp'] as int? ?? defaultBossMaxHp,
      weaponLevel: map['weaponLevel'] as int? ?? 0,
      bonusWeaponDamage: map['bonusWeaponDamage'] as int? ?? 0,
      isRageActive: map['isRageActive'] as bool? ?? false,
      isWisdomActive: map['isWisdomActive'] as bool? ?? false,
      lockedQuestId: map['lockedQuestId'] as String?,
      critRollsUsed: map['critRollsUsed'] as int? ?? 0,
      totalDamageDealt: map['totalDamageDealt'] as int? ?? 0,
      ragePotions: map['ragePotions'] as int? ?? 0,
      wisdomElixirs: map['wisdomElixirs'] as int? ?? 0,
      meteorScrolls: map['meteorScrolls'] as int? ?? 0,
      sageAvatar: map['sageAvatar'] as String? ?? 'owl',
    );
  }
}

class StorageService {
  static const String questsKey = 'quests_data_v1';
  static const String gameStateKey = 'game_state_v1';

  final SharedPreferences? _prefs;

  StorageService([this._prefs]);

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  Future<List<Quest>> loadQuests() async {
    final prefs = await _getPrefs();
    final jsonString = prefs.getString(questsKey);
    if (jsonString == null) {
      return defaultQuests();
    }
    try {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((item) => Quest.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return defaultQuests();
    }
  }

  Future<bool> saveQuests(List<Quest> quests) async {
    final prefs = await _getPrefs();
    final jsonList = quests.map((q) => q.toMap()).toList();
    return prefs.setString(questsKey, jsonEncode(jsonList));
  }

  Future<GameStateData> loadGameState() async {
    final prefs = await _getPrefs();
    final jsonString = prefs.getString(gameStateKey);
    if (jsonString == null) {
      return const GameStateData();
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(jsonString) as Map<String, dynamic>;
      return GameStateData.fromMap(decoded);
    } catch (_) {
      return const GameStateData();
    }
  }

  Future<bool> saveGameState(GameStateData state) async {
    final prefs = await _getPrefs();
    return prefs.setString(gameStateKey, jsonEncode(state.toMap()));
  }

  static List<Quest> defaultQuests() {
    final now = DateTime.now();
    DateTime at(int hour, int minute) {
      var slot = DateTime(now.year, now.month, now.day, hour, minute);
      if (!slot.isAfter(now.add(const Duration(minutes: 20)))) {
        slot = slot.add(const Duration(days: 1));
      }
      return slot;
    }

    return [
      Quest(
        id: '1',
        title: 'Morning Hydration & Stretch',
        difficulty: QuestDifficulty.easy,
        deadline: at(10, 30),
      ),
      Quest(
        id: '2',
        title: 'Finish Sprint Design Review',
        difficulty: QuestDifficulty.hard,
        deadline: at(13, 0),
      ),
      Quest(
        id: '3',
        title: 'Clear 10 Inbox Messages',
        difficulty: QuestDifficulty.easy,
        deadline: at(15, 30),
      ),
      Quest(
        id: '4',
        title: 'Evening Study Session',
        difficulty: QuestDifficulty.hard,
        deadline: at(17, 0),
      ),
    ];
  }
}
