import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/blocking_service.dart';

class BlockedNumbersPage extends StatefulWidget {
  const BlockedNumbersPage({super.key});

  @override
  State<BlockedNumbersPage> createState() => _BlockedNumbersPageState();
}

class _BlockedNumbersPageState extends State<BlockedNumbersPage> {
  late Future<Set<String>> _blockedFuture;

  @override
  void initState() {
    super.initState();
    _blockedFuture = BlockingService.getBlockedNumbers();
  }

  Future<void> _refresh() async {
    setState(() {
      _blockedFuture = BlockingService.getBlockedNumbers();
    });
  }

  Future<void> _unblock(String number) async {
    await BlockingService.unblock(number);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context)!;

    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkScaffold : Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l10n.blockedNumbersTitle,
          style: AppTextStyles.headline(
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<Set<String>>(
        future: _blockedFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.blockedNumbersError,
                    style: AppTextStyles.subheadline(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _refresh,
                    child: Text(
                      l10n.retry,
                      style: AppTextStyles.subheadline(
                        color: AppColors.neonCyan,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final blocked = snapshot.data ?? <String>{};
          final sorted = blocked.toList()..sort();

          if (sorted.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 60,
                    color: isDark
                        ? AppColors.darkSurfaceContainer
                        : Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.blockedNumbersEmpty,
                    style: AppTextStyles.subheadline(
                      color: onSurface,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.blockedNumbersEmptySubtitle,
                    style: AppTextStyles.caption(
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: isDark
                  ? AppColors.neonPink.withValues(alpha: 0.15)
                  : AppColors.lightCardBorder,
            ),
            itemBuilder: (context, index) {
              final number = sorted[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  title: Text(
                    number,
                    style: AppTextStyles.subheadline(
                      color: onSurface,
                      weight: FontWeight.w600,
                    ),
                  ),
                  trailing: TextButton(
                    onPressed: () => _unblock(number),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      backgroundColor: isDark
                          ? AppColors.darkSurfaceContainer
                          : AppColors.systemGray6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      l10n.unblock,
                      style: AppTextStyles.caption2(
                        color: AppColors.danger,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
