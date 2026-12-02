import 'package:flutter/material.dart';

import '../services/app_blocker_service.dart';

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
      backgroundColor: const Color(0xFF1C202B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.apps, color: Color(0xFFFFB703), size: 22),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tambah Aplikasi Sandera',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: Colors.white54,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau package aplikasi...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: const Color(0xFF11131A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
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
                            color: Color(0xFFFFB703),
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
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredApps.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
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
                                : const Icon(
                                    Icons.android,
                                    color: Colors.white54,
                                    size: 32,
                                  ),
                            title: Text(
                              app.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              app.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white54,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFFFFB703),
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
