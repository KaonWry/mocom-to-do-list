import 'package:flutter/material.dart';

import '../dialogs/pick_ransom_app_dialog.dart';
import '../dialogs/sphinx_preview_dialog.dart';
import '../services/ai_service.dart';
import '../services/app_blocker_service.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

class AppBlockerScreen extends StatefulWidget {
  final AppBlockerService blockerService;
  final bool embedded;
  final bool? externalAppsLocked;
  final VoidCallback? onStateChanged;

  const AppBlockerScreen({
    super.key,
    required this.blockerService,
    this.embedded = false,
    this.externalAppsLocked,
    this.onStateChanged,
  });

  @override
  State<AppBlockerScreen> createState() => _AppBlockerScreenState();
}

class _AppBlockerScreenState extends State<AppBlockerScreen>
    with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _isAppsLocked = false;
  BlockerPermissionsStatus _permissions = const BlockerPermissionsStatus();
  List<BlockerAppInfo> _ransomApps = [];
  Map<String, dynamic>? _cachedSphinx;
  bool _isRefreshingSphinx = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppBlockerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.externalAppsLocked != widget.externalAppsLocked) {
      _refreshState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshState();
    }
  }

  Future<void> _refreshState() async {
    final permissions = await widget.blockerService.getPermissionsStatus();
    final blockerState = await widget.blockerService.getBlockerState();
    final blockedApps = await widget.blockerService.getBlockedAppsInfo();
    final cachedSphinx = await AiService.getCachedSphinxQuestion();

    if (!mounted) return;
    setState(() {
      _permissions = permissions;
      _isAppsLocked = blockerState.isAppsLocked;
      _ransomApps = blockedApps;
      _cachedSphinx = cachedSphinx;
      _isLoading = false;
    });
  }

  Future<void> _refreshSphinxQuestion() async {
    if (_isRefreshingSphinx) return;
    setState(() {
      _isRefreshingSphinx = true;
    });
    final fresh = await AiService.prefetchSphinxQuestion();
    if (!mounted) return;
    setState(() {
      _cachedSphinx = fresh;
      _isRefreshingSphinx = false;
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Soal Sphinx baru berhasil disiapkan untuk Lock Overlay!'),
      ),
    );
  }

  Widget _buildSphinxCard() {
    const sphinxColor = AppColors.mysticPurple;
    final hasCached = _cachedSphinx != null;
    final previewQuestion = _cachedSphinx?['question']?.toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: sphinxColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  AppIcons.psychologyAlt,
                  color: sphinxColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SPHINX GATE CHALLENGE',
                      style: AppTextStyles.labelSm.copyWith(
                        letterSpacing: 0.6,
                        color: sphinxColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasCached
                          ? 'Soal teka-teki siap di Lock Overlay (akses darurat 2 menit jika benar).'
                          : 'Belum ada cache soal. Tekan Perbarui untuk prefetch.',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (previewQuestion != null && previewQuestion.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Cache aktif: "$previewQuestion"',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelXs.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _isRefreshingSphinx ? null : _refreshSphinxQuestion,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: sphinxColor,
                    side: BorderSide(
                      color: sphinxColor.withValues(alpha: 0.5),
                    ),
                  ),
                  icon: _isRefreshingSphinx
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: sphinxColor,
                          ),
                        )
                      : const Icon(AppIcons.refresh, size: 16),
                  label: Text(
                    _isRefreshingSphinx ? 'Memuat...' : 'Perbarui Soal',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await showSphinxChallengeDialog(context);
                    final latest = await AiService.getCachedSphinxQuestion();
                    if (mounted) {
                      setState(() {
                        _cachedSphinx = latest;
                      });
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: sphinxColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(AppIcons.quiz, size: 16),
                  label: const Text(
                    'Uji Sphinx',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _addRansomApp() async {
    final alreadyAdded = _ransomApps.map((app) => app.packageName).toSet();
    final selectedApp = await showPickRansomAppDialog(
      context,
      blockerService: widget.blockerService,
      alreadyAddedPackages: alreadyAdded,
    );
    if (selectedApp == null || !mounted) return;

    final updated = [..._ransomApps, selectedApp]
      ..sort(
        (a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()),
      );
    setState(() {
      _ransomApps = updated;
    });
    await widget.blockerService.setBlockedPackages(
      updated.map((app) => app.packageName).toList(),
    );
    widget.onStateChanged?.call();
  }

  Future<void> _removeRansomApp(BlockerAppInfo app) async {
    if (_isAppsLocked) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak bisa melepas aplikasi sandera saat hukuman aktif! Selesaikan 1 quest dulu.',
          ),
        ),
      );
      return;
    }

    final updated = _ransomApps
        .where((item) => item.packageName != app.packageName)
        .toList();
    setState(() {
      _ransomApps = updated;
    });
    await widget.blockerService.setBlockedPackages(
      updated.map((item) => item.packageName).toList(),
    );
    widget.onStateChanged?.call();
  }

  Widget _buildStatusCard() {
    final Color accent;
    final Color tint;
    final IconData icon;
    final String title;
    final String description;

    if (_isAppsLocked) {
      accent = AppColors.error;
      tint = AppColors.errorContainer;
      icon = AppIcons.lock;
      title = 'STATUS: TERKUNCI';
      description =
          'Kamu melewati tenggat waktu quest. ${_ransomApps.length} aplikasi sandera diblokir hingga kamu menyelesaikan 1 quest aktif.';
    } else if (!_permissions.isReady) {
      accent = AppColors.tertiary;
      tint = AppColors.tertiaryContainer;
      icon = AppIcons.warning;
      title = 'IZIN ANDROID BELUM LENGKAP';
      description =
          'Aktifkan Overlay dan Accessibility Service di bawah agar Quest Rush bisa mengunci aplikasi sandera secara otomatis.';
    } else if (_ransomApps.isEmpty) {
      accent = AppColors.primary;
      tint = AppColors.skyTint;
      icon = AppIcons.shield;
      title = 'BELUM ADA APLIKASI SANDERA';
      description =
          'Tambahkan aplikasi hiburan yang ingin kamu jadikan sandera bila quest melewati tenggat waktu.';
    } else {
      accent = AppColors.secondary;
      tint = AppColors.sageMint;
      icon = AppIcons.verifiedUser;
      title = 'STATUS: SIAGA (${_ransomApps.length} SANDERA)';
      description =
          'Semua izin aktif. Jika ada quest yang melewati tenggat waktu, aplikasi sandera di bawah akan langsung dikunci.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLg.copyWith(color: accent),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required String subtitle,
    required VoidCallback onConfigure,
    Widget? footer,
  }) {
    const badgeColor = AppColors.tertiary;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.error, color: badgeColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelLg),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onConfigure,
                style: OutlinedButton.styleFrom(
                  foregroundColor: badgeColor,
                  side: const BorderSide(color: badgeColor),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                child: const Text('Aktifkan'),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 10),
            footer,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStatusCard(),
              const SizedBox(height: 12),
              _buildSphinxCard(),
              if (!_permissions.isReady ||
                  !_permissions.canScheduleExactAlarms) ...[
                const SizedBox(height: 20),
                Text(
                  'IZIN ANDROID',
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                if (!_permissions.hasOverlayPermission)
                  _buildPermissionTile(
                    title: 'Display Over Other Apps',
                    subtitle:
                        'Menampilkan layar kunci penuh di atas aplikasi sandera.',
                    onConfigure: widget.blockerService.openOverlaySettings,
                  ),
                if (!_permissions.isAccessibilityEnabled)
                  _buildPermissionTile(
                    title: 'Accessibility Service',
                    subtitle:
                        'Mendeteksi aplikasi sandera secara instan saat dibuka.',
                    onConfigure:
                        widget.blockerService.openAccessibilitySettings,
                    footer: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Android 13+ (APK sideload): Jika tombol Accessibility diblokir, buka Info Aplikasi → titik tiga kanan atas → Izinkan setelan terbatas.',
                              style: AppTextStyles.labelXs.copyWith(
                                color: AppColors.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed:
                                widget.blockerService.openAppInfoSettings,
                            child: const Text(
                              'Info App',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!_permissions.canScheduleExactAlarms)
                  _buildPermissionTile(
                    title: 'Alarms & Reminders',
                    subtitle:
                        'Agar tenggat waktu tetap mengunci aplikasi tepat waktu di latar belakang.',
                    onConfigure: widget.blockerService.openExactAlarmSettings,
                  ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'APLIKASI SANDERA (${_ransomApps.length})',
                    style: AppTextStyles.labelXs.copyWith(
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 1,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _addRansomApp,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(AppIcons.add, size: 16),
                    label: const Text(
                      'Tambah Aplikasi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_ransomApps.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.skyTint,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Icon(
                          AppIcons.apps,
                          size: 28,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada aplikasi sandera.',
                        style: AppTextStyles.titleMd,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tekan "+ Tambah Aplikasi" untuk memilih sendiri aplikasi yang ingin dikunci bila kamu gagal menyelesaikan quest tepat waktu.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ..._ransomApps.map(
                  (app) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: _isAppsLocked
                            ? AppColors.error.withValues(alpha: 0.45)
                            : Colors.transparent,
                      ),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: ListTile(
                      leading: app.iconBytes.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                app.iconBytes,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.skyTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                AppIcons.apps,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                      title: Text(
                        app.appName,
                        style: AppTextStyles.labelLg,
                      ),
                      subtitle: Text(
                        app.packageName,
                        style: AppTextStyles.labelXs.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          _isAppsLocked ? AppIcons.lock : AppIcons.delete,
                          color: _isAppsLocked
                              ? AppColors.error
                              : AppColors.mutedGray,
                        ),
                        tooltip: _isAppsLocked
                            ? 'Selesaikan 1 quest untuk melepas'
                            : 'Hapus dari sandera',
                        onPressed: () => _removeRansomApp(app),
                      ),
                    ),
                  ),
                ),
            ],
          );

    if (widget.embedded) {
      return ColoredBox(color: AppColors.questBoard, child: content);
    }

    return Scaffold(
      backgroundColor: AppColors.questBoard,
      appBar: AppBar(
        title: Text(
          'Pengaturan Kunci Aplikasi',
          style: AppTextStyles.headlineMd,
        ),
      ),
      body: content,
    );
  }
}
