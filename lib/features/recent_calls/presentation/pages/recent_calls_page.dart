import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../../shared/widgets/call_log_row.dart';
import '../widgets/call_filter_chip.dart';

/// UI-only — mirrors iOS `RecentCallsView`.
class RecentCallsPage extends StatelessWidget {
  const RecentCallsPage({super.key});

  static const _filters = [
    ('الكل', 3),
    ('فائتة', 1),
    ('واردة', 1),
    ('صادرة', 1),
    ('مزعجة', 1),
  ];

  @override
  Widget build(BuildContext context) {
    final grouped = DummyData.groupedRecentCalls;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: Theme.of(context).colorScheme.surface,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_horiz),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'الأخيرة',
                style: AppTextStyles.title2(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              titlePadding: const EdgeInsetsDirectional.only(
                start: 16,
                bottom: 16,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  for (var i = 0; i < _filters.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    CallFilterChip(
                      title: _filters[i].$1,
                      count: _filters[i].$2,
                      isSelected: i == 0,
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Divider(
              height: 1,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.neonPink.withValues(alpha: 0.15)
                  : AppColors.lightCardBorder,
            ),
          ),
          for (final section in grouped) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  section.$1,
                  style: AppTextStyles.subheadline(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final log = section.$2[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => context.push('/call-detail'),
                        child: CallLogRow(callLog: log),
                      ),
                    ),
                  );
                },
                childCount: section.$2.length,
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
