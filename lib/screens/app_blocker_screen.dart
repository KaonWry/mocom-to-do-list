import 'package:flutter/material.dart';

import '../dialogs/pick_ransom_app_dialog.dart';
import '../dialogs/sphinx_preview_dialog.dart';
import '../services/ai_service.dart';
import '../services/app_blocker_service.dart';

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
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSphinxCard() {
    const sphinxColor = Color(0xFF9D7BFF);
    final hasCached = _cachedSphinx != null;
    final previewQuestion = _cachedSphinx?['question']?.toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C202B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sphinxColor.withValues(alpha: 0.45)),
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
                  Icons.psychology_alt_rounded,
                  color: sphinxColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SPHINX GATE CHALLENGE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                        color: sphinxColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasCached
                          ? 'Soal teka-teki siap di Lock Overlay (akses darurat 2 menit jika benar).'
                          : 'Belum ada cache soal. Tekan Perbarui untuk prefetch.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.white70,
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
                color: const Color(0xFF11131A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Cache aktif: "$previewQuestion"',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.white60,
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
                    side: BorderSide(color: sphinxColor.withValues(alpha: 0.5)),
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
                      : const Icon(Icons.refresh_rounded, size: 16),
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
                  icon: const Icon(Icons.quiz_outlined, size: 16),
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
          behavior: SnackBarBehavior.floating,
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
    final IconData icon;
    final String title;
    final String description;

    if (_isAppsLocked) {
      accent = const Color(0xFFE63946);
      icon = Icons.lock;
      title = 'STATUS: TERKUNCI';
      description =
          'Kamu melewati tenggat waktu quest. ${_ransomApps.length} aplikasi sandera diblokir hingga kamu menyelesaikan 1 quest aktif.';
    } else if (!_permissions.isReady) {
      accent = Colors.amber;
      icon = Icons.warning_amber_rounded;
      title = 'IZIN ANDROID BELUM LENGKAP';
      description =
          'Aktifkan Overlay dan Accessibility Service di bawah agar Quest Rush bisa mengunci aplikasi sandera secara otomatis.';
    } else if (_ransomApps.isEmpty) {
      accent = Colors.lightBlueAccent;
      icon = Icons.shield_outlined;
      title = 'BELUM ADA APLIKASI SANDERA';
      description =
          'Tambahkan aplikasi hiburan yang ingin kamu jadikan sandera bila quest melewati tenggat waktu.';
    } else {
      accent = const Color(0xFF4CAF50);
      icon = Icons.verified_user;
      title = 'STATUS: SIAGA (${_ransomApps.length} SANDERA)';
      description =
          'Semua izin aktif. Jika ada quest yang melewati tenggat waktu, aplikasi sandera di bawah akan langsung dikunci.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C202B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.35,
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
    const badgeColor = Colors.amber;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C202B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: badgeColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onConfigure,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.amber,
                  side: BorderSide(
                    color: badgeColor.withValues(alpha: 0.5),
                  ),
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
            child: CircularProgressIndicator(color: Color(0xFFFFB703)),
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
                  const Text(
                    'IZIN ANDROID',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.white54,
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
                          color: const Color(0xFF11131A),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Android 13+ (APK sideload): Jika tombol Accessibility diblokir, buka Info Aplikasi → titik tiga kanan atas → Izinkan setelan terbatas.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white60,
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
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Colors.white54,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _addRansomApp,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB703),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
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
                      color: const Color(0xFF1C202B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.app_blocking_outlined,
                          size: 36,
                          color: Colors.white38,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada aplikasi sandera.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tekan "+ Tambah Aplikasi" untuk memilih sendiri aplikasi yang ingin dikunci bila kamu gagal menyelesaikan quest tepat waktu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.white60),
                        ),
                      ],
                    ),
                  )
                else
                  ..._ransomApps.map(
                    (app) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C202B),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _isAppsLocked
                              ? const Color(0xFFE63946).withValues(alpha: 0.45)
                              : Colors.white.withValues(alpha: 0.08),
                        ),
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
                            : const Icon(
                                Icons.android,
                                color: Colors.white54,
                                size: 32,
                              ),
                        title: Text(
                          app.appName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          app.packageName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white54,
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            _isAppsLocked
                                ? Icons.lock_outline
                                : Icons.delete_outline,
                            color: _isAppsLocked
                                ? Colors.redAccent
                                : Colors.white54,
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
      return content;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan Kunci Aplikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: content,
    );
  }
}
