import 'package:flutter/material.dart';

import '../services/app_blocker_service.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

Future<BlockerAppInfo?> showPickRansomAppDialog(
  BuildContext context, {
  required AppBlockerService blockerService,
  required Set<String> alreadyAddedPackages,
}) {
  return showDialog<BlockerAppInfo>(
    context: context,
    builder: (context) => _PickRansomAppDialog(
      blockerService: blockerService,
      alreadyAddedPackages: alreadyAddedPackages,
    ),
  );
}

class _PickRansomAppDialog extends StatefulWidget {
  final AppBlockerService blockerService;
  final Set<String> alreadyAddedPackages;

  const _PickRansomAppDialog({
    required this.blockerService,
    required this.alreadyAddedPackages,
  });

  @override
  State<_PickRansomAppDialog> createState() => _PickRansomAppDialogState();
}

class _PickRansomAppDialogState extends State<_PickRansomAppDialog> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  List<BlockerAppInfo> _availableApps = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadApps() async {
    final installed = await widget.blockerService.getInstalledApps();
    if (!mounted) return;
    setState(() {
      _availableApps = installed
          .where((app) => !widget.alreadyAddedPackages.contains(app.packageName))
          .toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lowerQuery = _query.trim().toLowerCase();
    final filteredApps = lowerQuery.isEmpty
        ? _availableApps
        : _availableApps.where((app) {
            return app.appName.toLowerCase().contains(lowerQuery) ||
                app.packageName.toLowerCase().contains(lowerQuery);
          }).toList();

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 540),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.skyTint,
                            borderRadius: BorderRadius.circular(AppRadius.base),
                          ),
                          child: const Icon(
                            AppIcons.apps,
                            color: AppColors.primary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tambah Aplikasi Sandera',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.headlineMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(AppIcons.close, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: AppColors.mutedGray,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                style: AppTextStyles.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau package aplikasi...',
                  prefixIcon: Icon(
                    AppIcons.search,
                    size: 18,
                    color: AppColors.mutedGray,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: _isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : filteredApps.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _availableApps.isEmpty
                                ? 'Tidak ada aplikasi lain yang tersedia.'
                                : 'Aplikasi "$_query" tidak ditemukan.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredApps.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final app = filteredApps[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelLg,
                            ),
                            subtitle: Text(
                              app.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelXs.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(
                              AppIcons.addCircle,
                              color: AppColors.primary,
                            ),
                            onTap: () => Navigator.pop(context, app),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
