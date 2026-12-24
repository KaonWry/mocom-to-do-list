import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'dialogs/add_quest_dialog.dart';
import 'dialogs/boss_defeated_dialog.dart';
import 'dialogs/confirm_quest_dialog.dart';
import 'dialogs/punishment_dialog.dart';
import 'dialogs/sage_chat_sheet.dart';
import 'models/boss_profile.dart';
import 'models/quest.dart';
import 'models/sage_avatar.dart';
import 'screens/app_blocker_screen.dart';
import 'screens/arena_tab.dart';
import 'screens/history_tab.dart';
import 'screens/sage_tab.dart';
import 'screens/shop_tab.dart';
import 'services/ai_service.dart';
import 'services/app_blocker_service.dart';
import 'services/storage_service.dart';
import 'theme/animations.dart';
import 'theme/app_theme.dart';
import 'utils/formatters.dart';

export 'models/boss_profile.dart';
export 'models/quest.dart';
export 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const QuestRouletteApp());
}

class QuestRouletteApp extends StatelessWidget {
  const QuestRouletteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChronoQuest — Gamified To-Do RPG',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainGameShell(),
    );
  }
}

class MainGameShell extends StatefulWidget {
  final AppBlockerService? appBlockerService;

  const MainGameShell({super.key, this.appBlockerService});

  @override
  State<MainGameShell> createState() => _MainGameShellState();
}

class _MainGameShellState extends State<MainGameShell>
    with WidgetsBindingObserver {
  final StorageService _storageService = StorageService();
  late final AppBlockerService _appBlockerService =
      widget.appBlockerService ?? const AppBlockerService();
  bool _isLoading = true;
  int _selectedTabIndex = 0;
  List<Quest> _quests = [];
  bool _isAppsLocked = false;
  int _blockedAppsCount = 0;

  final List<BossProfile> _bossRoster = defaultBossRoster;

  // RPG Boss & Player State
  int _bossLevel = 1;
  int _bossMaxHp = 100;
  int _bossCurrentHp = 100;
  int _playerLevel = 1;
  int _playerXp = 0;
  int _gold = 50;
  int _gems = 0;
  int _totalDamageDealt = 0;

  // Equipment, Inventory & Support Buff State
  int _weaponLevel = 0;
  int _bonusWeaponDamage = 0;
  bool _isRageActive = false;
  bool _isWisdomActive = false;
  bool _weaknessRule = true;
  int _ragePotions = 0;
  int _wisdomElixirs = 0;
  int _meteorScrolls = 0;
  String _sageAvatarId = 'owl';

  // Roulette & Timer State
  static const int _maxCritRollsPerBoss = 2;
  String? _lockedQuestId;
  int _critRollsUsed = 0;
  String? _spinningHighlightId;
  bool _isSpinning = false;
  Timer? _spinTimer;
  Timer? _deadlineTicker;
  final Random _random = Random();
  final List<Map<String, String>> _sageChatHistory = [];

  // Sage & combat feedback state
  String _sageReply = '';
  int _sageReplyVersion = 0;
  bool _isSageSending = false;
  List<SageQuestSuggestion> _sageSuggestedQuests = [];
  final Set<String> _addedSuggestionIds = {};
  int _damageEventId = 0;
  int _lastDamage = 0;
  bool _lastDamageCritical = false;
  bool _lastDamageWeakness = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedData();

    _deadlineTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkDeadlines();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _spinTimer?.cancel();
    _deadlineTicker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isLoading) {
      _refreshBlockerState();
      _checkDeadlines();
    }
  }

  Future<void> _loadSavedData() async {
    final loadedQuests = await _storageService.loadQuests();
    final loadedState = await _storageService.loadGameState();
    final blockerState = await _appBlockerService.getBlockerState();
    await _appBlockerService.getPermissionsStatus();

    int totalDmg = loadedState.totalDamageDealt;
    if (totalDmg == 0) {
      totalDmg = loadedQuests
          .where((q) => q.isDone)
          .fold<int>(
            0,
            (sum, q) => sum + (q.damageDealt ?? q.difficulty.damage),
          );
    }

    if (!mounted) return;
    setState(() {
      _quests = loadedQuests;
      _playerLevel = loadedState.playerLevel;
      _playerXp = loadedState.playerXp;
      _gold = loadedState.gold;
      _gems = loadedState.gems;
      _bossLevel = loadedState.bossLevel;
      _bossCurrentHp = loadedState.bossCurrentHp;
      _bossMaxHp = loadedState.bossMaxHp;
      _weaponLevel = loadedState.weaponLevel;
      _bonusWeaponDamage = loadedState.bonusWeaponDamage;
      _isRageActive = loadedState.isRageActive;
      _isWisdomActive = loadedState.isWisdomActive;
      _ragePotions = loadedState.ragePotions;
      _wisdomElixirs = loadedState.wisdomElixirs;
      _meteorScrolls = loadedState.meteorScrolls;
      _sageAvatarId = loadedState.sageAvatar;
      final hasActiveLockedQuest =
          loadedState.lockedQuestId != null &&
          loadedQuests.any(
            (q) => q.isActive && q.id == loadedState.lockedQuestId,
          );
      _lockedQuestId = hasActiveLockedQuest ? loadedState.lockedQuestId : null;
      _critRollsUsed = loadedState.critRollsUsed;
      _totalDamageDealt = totalDmg;
      _isAppsLocked = blockerState.isAppsLocked;
      _blockedAppsCount = blockerState.blockedPackages.length;
      _isLoading = false;
    });
    _appBlockerService.syncEarliestDeadline(_quests);
    unawaited(AiService.prefetchSphinxQuestion());
  }

  Future<void> _refreshBlockerState() async {
    final blockerState = await _appBlockerService.getBlockerState();
    await _appBlockerService.getPermissionsStatus();
    if (!mounted) return;
    setState(() {
      _isAppsLocked = blockerState.isAppsLocked;
      _blockedAppsCount = blockerState.blockedPackages.length;
    });
  }

  void _saveQuests() {
    if (_isLoading) return;
    _storageService.saveQuests(_quests);
    _appBlockerService.syncEarliestDeadline(_quests);
    unawaited(AiService.prefetchSphinxQuestion());
  }

  void _saveGameState() {
    if (_isLoading) return;
    _storageService.saveGameState(
      GameStateData(
        playerLevel: _playerLevel,
        playerXp: _playerXp,
        gold: _gold,
        gems: _gems,
        bossLevel: _bossLevel,
        bossCurrentHp: _bossCurrentHp,
        bossMaxHp: _bossMaxHp,
        weaponLevel: _weaponLevel,
        bonusWeaponDamage: _bonusWeaponDamage,
        isRageActive: _isRageActive,
        isWisdomActive: _isWisdomActive,
        lockedQuestId: _lockedQuestId,
        critRollsUsed: _critRollsUsed,
        totalDamageDealt: _totalDamageDealt,
        ragePotions: _ragePotions,
        wisdomElixirs: _wisdomElixirs,
        meteorScrolls: _meteorScrolls,
        sageAvatar: _sageAvatarId,
      ),
    );
  }

  BossProfile get _currentBoss =>
      _bossRoster[(_bossLevel - 1) % _bossRoster.length];

  int get _xpToNextLevel => _playerLevel * 100;
  int get _currentBossGoldReward => 50 + (_bossLevel * 25);
  int get _weaponUpgradeCost => 50 + (_weaponLevel * 35);
  int get _playerMaxLp => 100;
  int get _heroAtk => 30 + _bonusWeaponDamage + (_playerLevel * 2);
  int get _inventoryCount => _ragePotions + _wisdomElixirs + _meteorScrolls;
  SageAvatar get _sageAvatar => sageAvatarById(_sageAvatarId);

  bool _isWeaknessQuest(Quest quest) =>
      _weaknessRule && quest.difficulty == _currentBoss.weakness;

  int get _hits {
    final now = DateTime.now();
    return _quests
        .where(
          (q) =>
              q.isDone &&
              q.finishedAt != null &&
              q.finishedAt!.year == now.year &&
              q.finishedAt!.month == now.month &&
              q.finishedAt!.day == now.day,
        )
        .length;
  }

  String get _activeSageReply => _sageReply.isNotEmpty
      ? _sageReply
      : _defaultSageReply();

  String _defaultSageReply() {
    final active = _quests.where((q) => q.isActive).toList();
    if (active.isEmpty) {
      return '“Post a new quest on the board, then I will chart your battle plan!”';
    }
    final first = active.first;
    return '“Start with ‘${first.title}’ to deal ${_calculateDamage(first)} DMG to ${_currentBoss.name}!”';
  }

  void _setSageReply(String text) {
    if (!mounted) return;
    setState(() {
      _sageReply = text;
      _sageReplyVersion++;
    });
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _goToTab(int index) {
    if (_selectedTabIndex == index) return;
    setState(() {
      _selectedTabIndex = index;
    });
    if (index == 1) _refreshBlockerState();
  }

  void _checkDeadlines() {
    if (_isLoading) return;
    final now = DateTime.now();
    final expiredQuests = _quests
        .where((q) => !q.isDone && !q.isFailed && now.isAfter(q.deadline))
        .toList();

    if (expiredQuests.isEmpty) {
      if (_quests.any((q) => q.isActive) && mounted) {
        setState(() {});
      }
      return;
    }

    for (final quest in expiredQuests) {
      quest.isFailed = true;

      if (_lockedQuestId == quest.id) {
        _lockedQuestId = null;
      }
    }

    final shouldLockApps = _blockedAppsCount > 0;
    if (shouldLockApps) {
      _appBlockerService.lockApps(expiredQuests.map((q) => q.title).toList());
      unawaited(AiService.prefetchSphinxQuestion());
    }

    setState(() {
      _bossCurrentHp = _bossMaxHp;
      if (shouldLockApps) {
        _isAppsLocked = true;
      }
    });
    _saveQuests();
    _saveGameState();

    if (!mounted) return;

    showPunishmentDialog(
      context,
      expiredQuests: expiredQuests,
      bossName: _currentBoss.name,
      bossMaxHp: _bossMaxHp,
      appsLocked: shouldLockApps,
      blockedAppsCount: _blockedAppsCount,
    );
  }

  int _calculateDamage(Quest quest) {
    final bool isCritical = quest.id == _lockedQuestId;
    final int baseDamage = quest.difficulty.damage + _bonusWeaponDamage;
    final double critMultiplier = isCritical ? 1.5 : 1.0;
    final double rageMultiplier = _isRageActive ? 2.0 : 1.0;
    final double weaknessMultiplier = _isWeaknessQuest(quest) ? 2.0 : 1.0;
    return (baseDamage *
            critMultiplier *
            rageMultiplier *
            weaknessMultiplier)
        .round();
  }

  int _calculateXp(Quest quest) {
    final bool isCritical = quest.id == _lockedQuestId;
    final double critMultiplier = isCritical ? 1.5 : 1.0;
    final double wisdomMultiplier = _isWisdomActive ? 2.0 : 1.0;
    return (quest.difficulty.xp * critMultiplier * wisdomMultiplier).round();
  }

  void _spinRoulette() {
    if (_isSpinning) return;

    final activeQuests = _quests.where((q) => q.isActive).toList();

    if (_lockedQuestId != null &&
        activeQuests.any((q) => q.id == _lockedQuestId)) {
      _showFeedback(
        'Selesaikan atau hapus quest crit saat ini sebelum spin lagi!',
      );
      return;
    }

    if (_critRollsUsed >= _maxCritRollsPerBoss) {
      _showFeedback(
        'Batas Crit Roll untuk Boss ini sudah habis (Maks $_maxCritRollsPerBoss kali per Boss)!',
      );
      return;
    }

    if (activeQuests.isEmpty) {
      _showFeedback('Semua quest aktif selesai! Tambahkan quest baru dulu.');
      return;
    }

    if (activeQuests.length == 1) {
      setState(() {
        _lockedQuestId = activeQuests.first.id;
        _critRollsUsed++;
      });
      _saveGameState();
      _showFeedback(
        'Target dikunci: "${activeQuests.first.title}" (1.5x CRIT!)',
      );
      return;
    }

    setState(() {
      _isSpinning = true;
      _lockedQuestId = null;
    });

    int ticks = 0;
    const maxTicks = 18;

    _spinTimer = Timer.periodic(const Duration(milliseconds: 85), (timer) {
      ticks++;
      final currentActive = _quests.where((q) => q.isActive).toList();
      if (currentActive.isEmpty) {
        timer.cancel();
        setState(() {
          _isSpinning = false;
          _spinningHighlightId = null;
        });
        return;
      }

      final randomQuest = currentActive[_random.nextInt(currentActive.length)];

      setState(() {
        _spinningHighlightId = randomQuest.id;
      });

      if (ticks >= maxTicks) {
        timer.cancel();
        setState(() {
          _isSpinning = false;
          _lockedQuestId = randomQuest.id;
          _critRollsUsed++;
          _spinningHighlightId = null;
        });
        _saveGameState();
        _showFeedback(
          'ROULETTE LOCKED: "${randomQuest.title}" (1.5x CRITICAL DMG!)',
        );
      }
    });
  }

  Future<void> _confirmCompleteQuest(Quest quest) async {
    if (!quest.isActive || _isSpinning) return;

    final isConfirmed = await showConfirmQuestDialog(
      context,
      quest: quest,
      bossName: _currentBoss.name,
      previewDamage: _calculateDamage(quest),
      previewXp: _calculateXp(quest),
      isCritical: quest.id == _lockedQuestId,
      bonusWeaponDamage: _bonusWeaponDamage,
      weaponLevel: _weaponLevel,
      isRageActive: _isRageActive,
      isWisdomActive: _isWisdomActive,
      isWeakness: _isWeaknessQuest(quest),
    );

    if (isConfirmed == true && mounted) {
      _executeQuestCompletion(quest);
    }
  }

  void _executeQuestCompletion(Quest quest) {
    final bool isCritical = quest.id == _lockedQuestId;
    final bool isWeakness = _isWeaknessQuest(quest);
    final int finalDamage = _calculateDamage(quest);
    final int gainedXp = _calculateXp(quest);

    final bool unlockedApps = _isAppsLocked;

    setState(() {
      quest.isDone = true;
      quest.finishedAt = DateTime.now();
      quest.damageDealt = finalDamage;

      if (isCritical) {
        _lockedQuestId = null;
      }

      _isRageActive = false;
      _isWisdomActive = false;
      _isAppsLocked = false;

      _playerXp += gainedXp;
      while (_playerXp >= _xpToNextLevel) {
        _playerXp -= _xpToNextLevel;
        _playerLevel++;
      }

      _bossCurrentHp = max(0, _bossCurrentHp - finalDamage);
      _totalDamageDealt += finalDamage;
      _gems += 15;

      _lastDamage = finalDamage;
      _lastDamageCritical = isCritical;
      _lastDamageWeakness = isWeakness;
      _damageEventId++;
    });
    _saveQuests();
    _saveGameState();
    if (unlockedApps) {
      _appBlockerService.unlockApps();
      unawaited(AiService.prefetchSphinxQuestion());
    }

    if (_bossCurrentHp == 0) {
      _handleBossDefeated();
    } else if (unlockedApps) {
      _showFeedback(
        'Quest selesai! Kunci aplikasi sandera dibuka (-$finalDamage DMG).',
      );
    } else {
      _showFeedback(
        isCritical
            ? 'CRITICAL HIT! -$finalDamage DMG ke ${_currentBoss.name} (+$gainedXp XP)'
            : 'Serangan berhasil! -$finalDamage DMG ke ${_currentBoss.name} (+$gainedXp XP)',
      );
    }
  }

  void _handleBossDefeated() {
    final defeatedBoss = _currentBoss;
    final defeatedLevel = _bossLevel;
    final earnedGold = _currentBossGoldReward;

    setState(() {
      _gold += earnedGold;
      _gems += 50;
      _bossLevel++;
      _bossMaxHp = 100 + (_bossLevel - 1) * 40;
      _bossCurrentHp = _bossMaxHp;
      _critRollsUsed = 0;
    });
    _saveGameState();

    final nextBoss = _currentBoss;

    showBossDefeatedDialog(
      context,
      defeatedBoss: defeatedBoss,
      defeatedLevel: defeatedLevel,
      earnedGold: earnedGold,
      nextBoss: nextBoss,
      nextBossLevel: _bossLevel,
      nextBossMaxHp: _bossMaxHp,
    );
  }

  void _buyWeaponUpgrade() {
    final cost = _weaponUpgradeCost;
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup! Kalahkan Boss untuk mendapat Gold.');
      return;
    }

    setState(() {
      _gold -= cost;
      _weaponLevel++;
      _bonusWeaponDamage += 5;
    });
    _saveGameState();
    _showFeedback(
      'Senjata ditingkatkan ke Lv.${_weaponLevel + 1} (+$_bonusWeaponDamage Base DMG)!',
    );
  }

  void _buyRagePotion() {
    const cost = 40;
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _ragePotions++;
    });
    _saveGameState();
    _showFeedback('Rage Potion disimpan di Inventory! Pakai saat bertarung.');
  }

  void _buyWisdomElixir() {
    const cost = 35;
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _wisdomElixirs++;
    });
    _saveGameState();
    _showFeedback('Wisdom Elixir disimpan di Inventory! Pakai saat bertarung.');
  }

  void _buyMeteorScroll() {
    const cost = 65;
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _meteorScrolls++;
    });
    _saveGameState();
    _showFeedback('Meteor Scroll disimpan di Inventory! Pakai saat bertarung.');
  }

  void _useRagePotion() {
    if (_ragePotions <= 0) {
      _showFeedback('Rage Potion habis. Beli lagi di Shop.');
      return;
    }
    if (_isRageActive) {
      _showFeedback('Rage Potion sudah aktif untuk quest berikutnya!');
      return;
    }

    setState(() {
      _ragePotions--;
      _isRageActive = true;
    });
    _saveGameState();
    _showFeedback('Rage Potion aktif! Quest berikutnya menghasilkan 2x DMG.');
  }

  void _useWisdomElixir() {
    if (_wisdomElixirs <= 0) {
      _showFeedback('Wisdom Elixir habis. Beli lagi di Shop.');
      return;
    }
    if (_isWisdomActive) {
      _showFeedback('Wisdom Elixir sudah aktif untuk quest berikutnya!');
      return;
    }

    setState(() {
      _wisdomElixirs--;
      _isWisdomActive = true;
    });
    _saveGameState();
    _showFeedback('Wisdom Elixir aktif! Quest berikutnya memberi 2x EXP.');
  }

  void _useMeteorScroll() {
    const scrollDamage = 50;
    if (_meteorScrolls <= 0) {
      _showFeedback('Meteor Scroll habis. Beli lagi di Shop.');
      return;
    }

    setState(() {
      _meteorScrolls--;
      _bossCurrentHp = max(0, _bossCurrentHp - scrollDamage);
      _totalDamageDealt += scrollDamage;
      _lastDamage = scrollDamage;
      _lastDamageCritical = false;
      _lastDamageWeakness = false;
      _damageEventId++;
    });
    _saveGameState();

    if (_bossCurrentHp == 0) {
      _handleBossDefeated();
    } else {
      _showFeedback(
        'METEOR STRIKE! -$scrollDamage HP ke ${_currentBoss.name}!',
      );
    }
  }

  void _selectSageAvatar(String id) {
    if (_sageAvatarId == id) return;
    setState(() {
      _sageAvatarId = id;
    });
    _saveGameState();
    _showFeedback('Avatar Sage diganti ke ${sageAvatarById(id).name}!');
  }

  Future<void> _openAddQuestDialog() async {
    final newQuest = await showAddQuestDialog(context);
    if (newQuest != null && mounted) {
      setState(() {
        _quests.insert(0, newQuest);
      });
      _saveQuests();
    }
  }

  String _buildSageGameStateContext() {
    final now = DateTime.now();
    final activeQuests = _quests.where((q) => q.isActive).toList();
    final questSummary = activeQuests.isEmpty
        ? '- Tidak ada quest aktif saat ini.'
        : activeQuests
              .map((q) {
                final isCrit = q.id == _lockedQuestId ? ' [CRIT 1.5x]' : '';
                final remaining = formatRemainingTime(q.deadline);
                return '- ${q.title} (${q.difficulty.label}, ${_calculateDamage(q)} DMG, tenggat: $remaining)$isCrit';
              })
              .join('\n');

    return '''
Waktu sekarang: ${formatDateTime(now)}
Waktu ISO sekarang: ${now.toIso8601String().split('.').first}
Hero Level: $_playerLevel (XP: $_playerXp/$_xpToNextLevel), Gold: $_gold G, Gems: $_gems
Senjata: Lv.$_weaponLevel (+$_bonusWeaponDamage DMG), Weakness 2x: ${_weaknessRule ? 'Aktif' : 'Tidak'}
Rage 2x: ${_isRageActive ? 'Aktif' : 'Tidak'}, Wisdom 2x: ${_isWisdomActive ? 'Aktif' : 'Tidak'}
Inventory: $_ragePotions Rage Potion, $_wisdomElixirs Wisdom Elixir, $_meteorScrolls Meteor Scroll
Boss Saat Ini: ${_currentBoss.name} Lv.$_bossLevel (Sisa Life Points Boss: $_bossCurrentHp/$_bossMaxHp, Weakness: ${_currentBoss.weakness.label})
Status App Blocker: ${_isAppsLocked ? 'TERKUNCI ($_blockedAppsCount aplikasi sandera)' : 'Aman'}
Daftar Quest Aktif (${activeQuests.length}):
$questSummary
''';
  }

  Future<void> _openSageChat() async {
    await showSageChatSheet(
      context,
      avatarAsset: _sageAvatar.asset,
      chatHistory: _sageChatHistory,
      gameStateContextBuilder: _buildSageGameStateContext,
    );
    if (!mounted) return;
    final lastModel = _sageChatHistory.cast<Map<String, String>?>().lastWhere(
      (m) => m?['role'] == 'model',
      orElse: () => null,
    );
    if (lastModel != null && lastModel['text'] != null) {
      _setSageReply(lastModel['text']!);
    }
  }

  Future<void> _sendSageMessage(String text) async {
    if (_isSageSending) return;
    setState(() {
      _sageChatHistory.add({'role': 'user', 'text': text});
      _isSageSending = true;
    });
    final response = await AiService.askSageWithActions(
      List<Map<String, String>>.from(_sageChatHistory),
      _buildSageGameStateContext(),
    );
    if (!mounted) return;
    setState(() {
      _sageChatHistory.add({'role': 'model', 'text': response.reply});
      _sageReply = response.reply;
      _sageSuggestedQuests = response.suggestedQuests;
      _addedSuggestionIds.clear();
      _sageReplyVersion++;
      _isSageSending = false;
    });
  }

  void _addSuggestedQuest(SageQuestSuggestion suggestion) {
    if (_addedSuggestionIds.contains(suggestion.id)) return;
    final newQuest = suggestion.toQuest();
    setState(() {
      _quests.insert(0, newQuest);
      _addedSuggestionIds.add(suggestion.id);
    });
    _saveQuests();
    _showFeedback('Quest "${newQuest.title}" ditambahkan ke Arena!');
  }

  void _addAllSuggestedQuests() {
    final pending = _sageSuggestedQuests
        .where((s) => !_addedSuggestionIds.contains(s.id))
        .toList();
    if (pending.isEmpty) return;

    final now = DateTime.now();
    final created = pending.map((s) => s.toQuest(now: now)).toList();
    setState(() {
      _quests.insertAll(0, created);
      for (final s in pending) {
        _addedSuggestionIds.add(s.id);
      }
    });
    _saveQuests();
    _showFeedback('${created.length} quest ditambahkan ke Arena!');
  }

  void _toggleWeaknessRule() {
    final next = !_weaknessRule;
    setState(() {
      _weaknessRule = next;
      _sageReply = next
          ? '“Weakness rule armed! ${_currentBoss.weakness.label} quests now deal 2x DMG to ${_currentBoss.name}.”'
          : '“Weakness rule paused. Quest damage is back to normal.”';
      _sageReplyVersion++;
    });
  }

  void _askFaq() {
    _setSageReply(
      '“Tip: ${_currentBoss.weakness.label} quests deal 2x DMG to ${_currentBoss.name} on Stage $_bossLevel! Finish them before the timer hits 00:00:00.”',
    );
  }

  void _sortQuests(String mode) {
    final active = _quests.where((q) => q.isActive).toList();
    final inactive = _quests.where((q) => !q.isActive).toList();
    final weakness = _currentBoss.weakness;

    int weaknessRank(Quest q) => q.difficulty == weakness ? 0 : 1;

    switch (mode) {
      case 'quick':
        active.sort((a, b) {
          final byDifficulty = a.difficulty.index.compareTo(b.difficulty.index);
          return byDifficulty != 0
              ? byDifficulty
              : a.deadline.compareTo(b.deadline);
        });
        break;
      case 'urgent':
        active.sort((a, b) => a.deadline.compareTo(b.deadline));
        break;
      default:
        active.sort((a, b) {
          final byWeakness = weaknessRank(a).compareTo(weaknessRank(b));
          return byWeakness != 0
              ? byWeakness
              : a.deadline.compareTo(b.deadline);
        });
        break;
    }

    final easyCount = active
        .where((q) => q.difficulty == QuestDifficulty.easy)
        .length;

    setState(() {
      _quests = [...active, ...inactive];
      switch (mode) {
        case 'quick':
          _sageReply =
              '“Easy tasks queued first! Clear $easyCount quick ${easyCount == 1 ? 'win' : 'wins'} for a fast combo.”';
          break;
        case 'urgent':
          _sageReply =
              '“Urgent quests moved to the top — strike before the timer runs out!”';
          break;
        default:
          _sageReply =
              '“Smart order applied: ${weakness.label} quests first, then the nearest deadline.”';
          break;
      }
      _sageReplyVersion++;
    });
    _saveQuests();

    if (mode == 'smart') {
      _showFeedback('Smart Quest Order applied!');
    }
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => StatefulBuilder(
          builder: (context, setLocalState) {
            final historyQuests = _quests.where((q) => !q.isActive).toList()
              ..sort(
                (a, b) => (b.finishedAt ?? DateTime.now()).compareTo(
                  a.finishedAt ?? DateTime.now(),
                ),
              );
            return HistoryTab(
              historyQuests: historyQuests,
              totalDamageDealt: _totalDamageDealt,
              onClearHistory: () {
                setState(() {
                  _quests.removeWhere((q) => !q.isActive);
                });
                _saveQuests();
                setLocalState(() {});
                _showFeedback('Riwayat quest dibersihkan.');
              },
            );
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppBlockerScreen(
          blockerService: _appBlockerService,
          onStateChanged: _refreshBlockerState,
        ),
      ),
    );
    if (mounted) _refreshBlockerState();
  }

  void _openShop() {
    showShopSheet(
      context,
      getGold: () => _gold,
      getWeaponLevel: () => _weaponLevel,
      getBonusWeaponDamage: () => _bonusWeaponDamage,
      getWeaponUpgradeCost: () => _weaponUpgradeCost,
      getRagePotions: () => _ragePotions,
      getWisdomElixirs: () => _wisdomElixirs,
      getMeteorScrolls: () => _meteorScrolls,
      onBuyWeaponUpgrade: () async => _buyWeaponUpgrade(),
      onBuyRagePotion: () async => _buyRagePotion(),
      onBuyWisdomElixir: () async => _buyWisdomElixir(),
      onBuyMeteorScroll: () async => _buyMeteorScroll(),
    );
  }

  void _openInventory() {
    showInventorySheet(
      context,
      getRagePotions: () => _ragePotions,
      getWisdomElixirs: () => _wisdomElixirs,
      getMeteorScrolls: () => _meteorScrolls,
      isRageActive: () => _isRageActive,
      isWisdomActive: () => _isWisdomActive,
      onUseRagePotion: () async => _useRagePotion(),
      onUseWisdomElixir: () async => _useWisdomElixir(),
      onUseMeteorScroll: () async => _useMeteorScroll(),
      onOpenShop: _openShop,
    );
  }

  void _openDex() {
    showBossDexSheet(
      context,
      roster: _bossRoster,
      bossLevel: _bossLevel,
    );
  }

  Widget _buildActiveTab() {
    final activeQuests = _quests.where((q) => q.isActive).toList();

    switch (_selectedTabIndex) {
      case 1:
        return HeroHubTab(
          gold: _gold,
          gems: _gems,
          playerLevel: _playerLevel,
          weaponLevel: _weaponLevel,
          bonusWeaponDamage: _bonusWeaponDamage,
          weaponUpgradeCost: _weaponUpgradeCost,
          activeQuestCount: activeQuests.length,
          isRageActive: _isRageActive,
          isWisdomActive: _isWisdomActive,
          inventoryCount: _inventoryCount,
          onLevelUpWeapon: _buyWeaponUpgrade,
          onOpenBattle: () => _goToTab(0),
          onOpenSettings: _openSettings,
          onOpenHistory: _openHistory,
          onOpenInventory: _openInventory,
          onOpenShop: _openShop,
          onOpenDex: _openDex,
        );
      case 2:
        return SageTab(
          avatar: _sageAvatar,
          onSelectAvatar: _selectSageAvatar,
          boss: _currentBoss,
          bossLevel: _bossLevel,
          activeQuests: activeQuests,
          weaknessRule: _weaknessRule,
          reply: _activeSageReply,
          replyVersion: _sageReplyVersion,
          isSending: _isSageSending,
          hasChatHistory: _sageChatHistory.isNotEmpty,
          suggestedQuests: _sageSuggestedQuests,
          addedSuggestionIds: _addedSuggestionIds,
          onSend: _sendSageMessage,
          onAddSuggestedQuest: _addSuggestedQuest,
          onAddAllSuggestedQuests: _addAllSuggestedQuests,
          onToggleWeakness: _toggleWeaknessRule,
          onSortQuests: _sortQuests,
          onAskFaq: _askFaq,
          onOpenChatHistory: _openSageChat,
          onBack: () => _goToTab(0),
        );
      default:
        return ArenaTab(
          boss: _currentBoss,
          bossLevel: _bossLevel,
          bossCurrentHp: _bossCurrentHp,
          bossMaxHp: _bossMaxHp,
          currentBossGoldReward: _currentBossGoldReward,
          weaponLevel: _weaponLevel,
          bonusWeaponDamage: _bonusWeaponDamage,
          sageAvatar: _sageAvatar,
          inventoryCount: _inventoryCount,
          playerLevel: _playerLevel,
          heroAtk: _heroAtk,
          playerMaxLp: _playerMaxLp,
          isRageActive: _isRageActive,
          isWisdomActive: _isWisdomActive,
          weaknessRule: _weaknessRule,
          activeQuests: activeQuests,
          lockedQuestId: _lockedQuestId,
          spinningHighlightId: _spinningHighlightId,
          isSpinning: _isSpinning,
          critRollsUsed: _critRollsUsed,
          maxCritRolls: _maxCritRollsPerBoss,
          hits: _hits,
          damageEventId: _damageEventId,
          lastDamage: _lastDamage,
          lastDamageCritical: _lastDamageCritical,
          lastDamageWeakness: _lastDamageWeakness,
          onSpinRoulette: _spinRoulette,
          onAddQuest: _openAddQuestDialog,
          onOpenUpgrade: () => _goToTab(1),
          onOpenSage: () => _goToTab(2),
          onOpenInventory: _openInventory,
          onCompleteQuest: _confirmCompleteQuest,
          onDeleteQuest: (quest) {
            if (quest.isFailed || DateTime.now().isAfter(quest.deadline)) {
              _showFeedback(
                'Quest yang sudah melewati tenggat tidak bisa dihapus!',
              );
              return;
            }
            setState(() {
              if (_lockedQuestId == quest.id) {
                _lockedQuestId = null;
              }
              _quests.removeWhere((q) => q.id == quest.id);
            });
            _saveQuests();
            _saveGameState();
          },
          calculateDamage: _calculateDamage,
          isAppsLocked: _isAppsLocked,
          blockedAppsCount: _blockedAppsCount,
          onOpenAppBlocker: _openSettings,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.warmCream,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final noMotion = reduceMotion(context);

    return PopScope(
      canPop: _selectedTabIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedTabIndex != 0) {
          _goToTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.warmCream,
        body: AnimatedSwitcher(
          duration: noMotion ? Duration.zero : AppDurations.surfaceEnter,
          reverseDuration: noMotion ? Duration.zero : AppDurations.surfaceExit,
          switchInCurve: AppCurves.easeOut,
          switchOutCurve: AppCurves.surfaceExit,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.035, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: AppCurves.easeOut)),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1).animate(
                    CurvedAnimation(parent: animation, curve: AppCurves.easeOut),
                  ),
                  child: child,
                ),
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<int>(_selectedTabIndex),
            child: _buildActiveTab(),
          ),
        ),
      ),
    );
  }
}
