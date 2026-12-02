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
import 'screens/app_blocker_screen.dart';
import 'screens/arena_tab.dart';
import 'screens/history_tab.dart';
import 'screens/shop_tab.dart';
import 'services/ai_service.dart';
import 'services/app_blocker_service.dart';
import 'services/storage_service.dart';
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
      title: 'Quest Roulette RPG',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF11131A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFB703),
          secondary: Color(0xFFE63946),
          surface: Color(0xFF1C202B),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1C202B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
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
  bool _hasBlockerPermissions = false;

  final List<BossProfile> _bossRoster = defaultBossRoster;

  // RPG Boss & Player State
  int _bossLevel = 1;
  int _bossMaxHp = 100;
  int _bossCurrentHp = 100;
  int _playerLevel = 1;
  int _playerXp = 0;
  int _gold = 50;
  int _totalDamageDealt = 0;

  // Equipment & Support Buff State
  int _weaponLevel = 0;
  int _bonusWeaponDamage = 0;
  bool _isRageActive = false;
  bool _isWisdomActive = false;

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
    final permissions = await _appBlockerService.getPermissionsStatus();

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
      _bossLevel = loadedState.bossLevel;
      _bossCurrentHp = loadedState.bossCurrentHp;
      _bossMaxHp = loadedState.bossMaxHp;
      _weaponLevel = loadedState.weaponLevel;
      _bonusWeaponDamage = loadedState.bonusWeaponDamage;
      _isRageActive = loadedState.isRageActive;
      _isWisdomActive = loadedState.isWisdomActive;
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
      _hasBlockerPermissions = permissions.isReady;
      _isLoading = false;
    });
    _appBlockerService.syncEarliestDeadline(_quests);
    unawaited(AiService.prefetchSphinxQuestion());
  }

  Future<void> _refreshBlockerState() async {
    final blockerState = await _appBlockerService.getBlockerState();
    final permissions = await _appBlockerService.getPermissionsStatus();
    if (!mounted) return;
    setState(() {
      _isAppsLocked = blockerState.isAppsLocked;
      _blockedAppsCount = blockerState.blockedPackages.length;
      _hasBlockerPermissions = permissions.isReady;
    });
  }

  void _openAppBlockerTab() {
    setState(() {
      _selectedTabIndex = 3;
    });
    _refreshBlockerState();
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
      ),
    );
  }

  BossProfile get _currentBoss =>
      _bossRoster[(_bossLevel - 1) % _bossRoster.length];

  int get _xpToNextLevel => _playerLevel * 100;
  int get _currentBossGoldReward => 50 + (_bossLevel * 25);
  int get _weaponUpgradeCost => 50 + (_weaponLevel * 35);

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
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
    return (baseDamage * critMultiplier * rageMultiplier).round();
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
    );

    if (isConfirmed == true && mounted) {
      _executeQuestCompletion(quest);
    }
  }

  void _executeQuestCompletion(Quest quest) {
    final bool isCritical = quest.id == _lockedQuestId;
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
      'Senjata ditingkatkan ke Lv.$_weaponLevel (+$_bonusWeaponDamage Base DMG)!',
    );
  }

  void _buyRagePotion() {
    const cost = 40;
    if (_isRageActive) {
      _showFeedback('Rage Potion sudah aktif untuk quest berikutnya!');
      return;
    }
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _isRageActive = true;
    });
    _saveGameState();
    _showFeedback('Rage Potion aktif! Quest berikutnya menghasilkan 2x DMG.');
  }

  void _buyWisdomElixir() {
    const cost = 35;
    if (_isWisdomActive) {
      _showFeedback('Wisdom Elixir sudah aktif untuk quest berikutnya!');
      return;
    }
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _isWisdomActive = true;
    });
    _saveGameState();
    _showFeedback('Wisdom Elixir aktif! Quest berikutnya memberi 2x EXP.');
  }

  void _buyMeteorScroll() {
    const cost = 65;
    const scrollDamage = 50;
    if (_gold < cost) {
      _showFeedback('Gold tidak cukup (Butuh $cost Gold).');
      return;
    }

    setState(() {
      _gold -= cost;
      _bossCurrentHp = max(0, _bossCurrentHp - scrollDamage);
      _totalDamageDealt += scrollDamage;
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
Hero Level: $_playerLevel (XP: $_playerXp/$_xpToNextLevel), Gold: $_gold G
Senjata: Lv.$_weaponLevel (+$_bonusWeaponDamage DMG), Rage 2x: ${_isRageActive ? 'Aktif' : 'Tidak'}, Wisdom 2x: ${_isWisdomActive ? 'Aktif' : 'Tidak'}
Boss Saat Ini: ${_currentBoss.name} Lv.$_bossLevel (Sisa Life Points Boss: $_bossCurrentHp/$_bossMaxHp)
Status App Blocker: ${_isAppsLocked ? 'TERKUNCI ($_blockedAppsCount aplikasi sandera)' : 'Aman'}
Daftar Quest Aktif (${activeQuests.length}):
$questSummary
''';
  }

  Future<void> _openSageChat() async {
    await showSageChatSheet(
      context,
      chatHistory: _sageChatHistory,
      gameStateContextBuilder: _buildSageGameStateContext,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF11131A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFB703)),
        ),
      );
    }

    final activeQuests = _quests.where((q) => q.isActive).toList();
    final historyQuests = _quests.where((q) => !q.isActive).toList()
      ..sort(
        (a, b) => (b.finishedAt ?? DateTime.now()).compareTo(
          a.finishedAt ?? DateTime.now(),
        ),
      );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Quest Rush',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1),
        ),
        actions: [
          Container(
            height: 36,
            margin: const EdgeInsets.only(right: 8, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on,
                    size: 15,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_gold G',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 36,
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.lightBlueAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.lightBlueAccent.withValues(alpha: 0.5),
              ),
            ),
            child: Center(
              child: Text(
                'Lv.$_playerLevel ($_playerXp/$_xpToNextLevel)',
                style: const TextStyle(
                  color: Colors.lightBlueAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [
          ArenaTab(
            boss: _currentBoss,
            bossLevel: _bossLevel,
            bossCurrentHp: _bossCurrentHp,
            bossMaxHp: _bossMaxHp,
            currentBossGoldReward: _currentBossGoldReward,
            weaponLevel: _weaponLevel,
            bonusWeaponDamage: _bonusWeaponDamage,
            isRageActive: _isRageActive,
            isWisdomActive: _isWisdomActive,
            activeQuests: activeQuests,
            lockedQuestId: _lockedQuestId,
            spinningHighlightId: _spinningHighlightId,
            isSpinning: _isSpinning,
            critRollsUsed: _critRollsUsed,
            maxCritRolls: _maxCritRollsPerBoss,
            onSpinRoulette: _spinRoulette,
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
            onOpenAppBlocker: _openAppBlockerTab,
          ),
          ShopTab(
            gold: _gold,
            weaponLevel: _weaponLevel,
            bonusWeaponDamage: _bonusWeaponDamage,
            weaponUpgradeCost: _weaponUpgradeCost,
            isRageActive: _isRageActive,
            isWisdomActive: _isWisdomActive,
            onBuyWeaponUpgrade: _buyWeaponUpgrade,
            onBuyRagePotion: _buyRagePotion,
            onBuyWisdomElixir: _buyWisdomElixir,
            onBuyMeteorScroll: _buyMeteorScroll,
          ),
          HistoryTab(
            historyQuests: historyQuests,
            totalDamageDealt: _totalDamageDealt,
            onClearHistory: () {
              setState(() {
                _quests.removeWhere((q) => !q.isActive);
              });
              _saveQuests();
              _showFeedback('Riwayat quest dibersihkan.');
            },
          ),
          AppBlockerScreen(
            blockerService: _appBlockerService,
            embedded: true,
            externalAppsLocked: _isAppsLocked,
            onStateChanged: _refreshBlockerState,
          ),
        ],
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.extended(
                  heroTag: 'sage_fab',
                  onPressed: _openSageChat,
                  backgroundColor: const Color(0xFF9D7BFF),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text(
                    'Tanya Sage',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.extended(
                  heroTag: 'add_quest_fab',
                  onPressed: _openAddQuestDialog,
                  backgroundColor: const Color(0xFFFFB703),
                  foregroundColor: Colors.black,
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Quest Baru',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1C202B),
        indicatorColor: const Color(0xFFFFB703).withValues(alpha: 0.25),
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
          if (index == 3) {
            _refreshBlockerState();
          }
        },
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: activeQuests.isNotEmpty,
              label: Text('${activeQuests.length}'),
              child: const Icon(Icons.sports_kabaddi_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: activeQuests.isNotEmpty,
              label: Text('${activeQuests.length}'),
              child: const Icon(Icons.sports_kabaddi, color: Color(0xFFFFB703)),
            ),
            label: 'Arena',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Color(0xFFFFB703)),
            label: 'Shop',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Color(0xFFFFB703)),
            label: 'History',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _isAppsLocked || _blockedAppsCount > 0,
              backgroundColor: _isAppsLocked
                  ? const Color(0xFFE63946)
                  : (_hasBlockerPermissions
                        ? const Color(0xFF4CAF50)
                        : Colors.amber),
              label: Text(
                _isAppsLocked ? '!' : '$_blockedAppsCount',
                style: const TextStyle(color: Colors.white),
              ),
              child: Icon(
                _isAppsLocked ? Icons.lock_outline : Icons.settings_outlined,
              ),
            ),
            selectedIcon: Badge(
              isLabelVisible: _isAppsLocked || _blockedAppsCount > 0,
              backgroundColor: _isAppsLocked
                  ? const Color(0xFFE63946)
                  : (_hasBlockerPermissions
                        ? const Color(0xFF4CAF50)
                        : Colors.amber),
              label: Text(
                _isAppsLocked ? '!' : '$_blockedAppsCount',
                style: const TextStyle(color: Colors.white),
              ),
              child: Icon(
                _isAppsLocked ? Icons.lock : Icons.settings,
                color: _isAppsLocked
                    ? const Color(0xFFE63946)
                    : const Color(0xFFFFB703),
              ),
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
