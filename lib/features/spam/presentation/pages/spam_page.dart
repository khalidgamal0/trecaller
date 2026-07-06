import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/spam_service.dart';
import '../../../../shared/domain/entities/contact.dart';
import '../../../../shared/domain/entities/spam_dashboard_model.dart';

class SpamPage extends StatefulWidget {
  const SpamPage({super.key});

  @override
  State<SpamPage> createState() => _SpamPageState();
}

class _SpamPageState extends State<SpamPage> {
  final _service = SpamService();
  late Future<SpamDashboardModel> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _service.fetchDashboard();
  }

  Future<void> _refresh() {
    setState(() {
      _dashboardFuture = _service.fetchDashboard();
    });
    return _dashboardFuture;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FutureBuilder<SpamDashboardModel>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CustomScrollView(
              slivers: [
                _buildHeader(l10n),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          if (snapshot.hasError) {
            debugPrint('Error loading spam dashboard: ${snapshot.error}');
            return CustomScrollView(
              slivers: [
                _buildHeader(l10n),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorState(
                    l10n: l10n,
                    onRetry: () => setState(() {
                      _dashboardFuture = _service.fetchDashboard();
                    }),
                  ),
                ),
              ],
            );
          }

          final dashboard = snapshot.data;
          final effective = dashboard ?? SpamDashboardModel.empty();
          final reports = effective.recentReports;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              slivers: [
                _buildHeader(l10n),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _StatsCard(dashboard: effective, l10n: l10n),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Text(
                      l10n.spamRecentCalls,
                      style: AppTextStyles.subheadline(
                        color: theme.colorScheme.onSurface,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (reports.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptySpamState(l10n: l10n),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final report = reports[index];
                        final isItemDark = Theme.of(context).brightness == Brightness.dark;
                        return Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            right: 16,
                            bottom: 12,
                          ),
                          child: _SpamReportTile(
                            report: report,
                            l10n: l10n,
                            isDark: isItemDark,
                            onTap: () => context.push(
                              '/contact-detail',
                              extra: Contact(
                                id: report.id,
                                name: report.contactName,
                                phoneNumber: report.phoneNumber,
                                isSpam: true,
                                isBlocked: report.isBlocked,
                                spamReports: 1,
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: reports.length,
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SliverAppBar(
      pinned: true,
      expandedHeight: 65,
      backgroundColor: isDark ? AppColors.darkScaffold : Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          l10n.spamTitle,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        titlePadding: const EdgeInsetsDirectional.only(
          start: 16,
          bottom: 10,
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.dashboard, required this.l10n});

  final SpamDashboardModel dashboard;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;

    Widget inner = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.shield,
                  color: accentColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.spamBlockedCalls,
                      style: AppTextStyles.subheadline(
                        color: theme.colorScheme.onSurface,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.spamLast30Days,
                      style: AppTextStyles.caption(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${dashboard.totalBlocked}',
                style: AppTextStyles.title(
                  color: accentColor,
                ),
              ),
            ],
          ),
          Divider(
            height: 24,
            color: isDark
                ? AppColors.neonPink.withValues(alpha: 0.2)
                : AppColors.lightCardBorder,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.spamAutoBlocked,
                      style: AppTextStyles.caption(
                        color: theme.colorScheme.onSurfaceVariant,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dashboard.autoBlocked}',
                      style: AppTextStyles.title2(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: isDark
                    ? AppColors.neonPink.withValues(alpha: 0.2)
                    : AppColors.lightCardBorder,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.spamManualBlocked,
                      style: AppTextStyles.caption(
                        color: theme.colorScheme.onSurfaceVariant,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dashboard.manualBlocked}',
                      style: AppTextStyles.title2(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: inner,
      );
    }

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: inner,
    );
  }
}

class _SpamReportTile extends StatelessWidget {
  const _SpamReportTile({
    required this.report,
    required this.l10n,
    required this.isDark,
    this.onTap,
  });

  final SpamReportModel report;
  final AppLocalizations l10n;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget tile = Material(
      color: isDark ? AppColors.darkCard : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            report.contactName,
                            style: AppTextStyles.subheadline(
                              color: theme.colorScheme.onSurface,
                              weight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            l10n.spamLabel,
                            style: AppTextStyles.caption2(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (report.isBlocked) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.block,
                            size: 12,
                            color: Colors.orange.shade700,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.phoneNumber,
                      style: AppTextStyles.caption(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    report.timeLabel,
                    style: AppTextStyles.caption2(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    report.isBlocked
                        ? Icons.back_hand
                        : Icons.warning_amber_rounded,
                    size: 14,
                    color: report.isBlocked
                        ? Colors.orange.shade700
                        : AppColors.danger,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: tile,
      );
    }

    return tile;
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.l10n, this.onRetry});

  final AppLocalizations l10n;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 60,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.spamLoadingError,
              style: AppTextStyles.title2(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.spamLoadingErrorSubtitle,
              style: AppTextStyles.subheadline(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              MaterialButton(
                color: theme.colorScheme.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                onPressed: onRetry,
                child: Text(
                  l10n.retry,
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.surface,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptySpamState extends StatelessWidget {
  const _EmptySpamState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.phone_disabled,
              size: 60,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.spamEmptyTitle,
              style: AppTextStyles.title2(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.spamEmptySubtitle,
              style: AppTextStyles.subheadline(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
