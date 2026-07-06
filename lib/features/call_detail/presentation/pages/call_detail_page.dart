import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../../shared/domain/entities/call_log.dart';
import '../../../../shared/widgets/info_card.dart';

/// UI-only — mirrors iOS `CallDetailView`.
class CallDetailPage extends StatelessWidget {
  const CallDetailPage({super.key, this.callLog});

  final CallLog? callLog;

  CallLog get _log => callLog ?? DummyData.callDetailSample;

  @override
  Widget build(BuildContext context) {
    final log = _log;
    final isBlocked = log.isBlocked;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkScaffold : AppColors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            _CallInfo(callLog: log),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.phone,
                      label: 'اتصال',
                      color: AppColors.glowGreen,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.report,
                      label: 'إبلاغ',
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _ActionTile(
                      icon: isBlocked
                          ? Icons.back_hand_outlined
                          : Icons.back_hand,
                      label: isBlocked ? 'إلغاء الحظر' : 'حظر',
                      color: isBlocked ? Colors.grey : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  InfoCard(
                    icon: Icons.access_time,
                    title: 'وقت المكالمة',
                    value: log.timeLabel,
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 16),
                  InfoCard(
                    icon: Icons.timer_outlined,
                    title: 'المدة',
                    value: _formatDuration(log.durationSeconds),
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  InfoCard(
                    icon: Icons.swap_horiz,
                    title: 'نوع المكالمة',
                    value: log.type.arabicLabel,
                    color: _typeColor(log.type),
                  ),
                  if (log.isSpam) ...[
                    const SizedBox(height: 16),
                    const InfoCard(
                      icon: Icons.shield,
                      title: 'بلاغات المزعجة',
                      value: '12 بلاغاً',
                      color: AppColors.danger,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  static String _formatDuration(int seconds) {
    if (seconds <= 0) return '٠ ثانية';
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (minutes > 0) {
      return '$minutes دقيقة $secs ثانية';
    }
    return '$secs ثانية';
  }

  static Color _typeColor(CallType type) => switch (type) {
        CallType.incoming => AppColors.glowGreen,
        CallType.outgoing => Colors.blue,
        CallType.missed => AppColors.danger,
      };
}

class _CallInfo extends StatelessWidget {
  const _CallInfo({required this.callLog});

  final CallLog callLog;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (callLog.isSpam ? AppColors.danger : Colors.blue)
                    .withValues(alpha: 0.4),
                blurRadius: 25,
                spreadRadius: 5,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 50,
            backgroundColor: callLog.isSpam
                ? AppColors.danger.withValues(alpha: 0.1)
                : Colors.blue.withValues(alpha: 0.1),
            child: callLog.isSpam
                ? const Icon(
                    Icons.warning_amber_rounded,
                    size: 40,
                    color: AppColors.danger,
                  )
                : Text(
                    callLog.contactName.isNotEmpty
                        ? callLog.contactName[0]
                        : '?',
                    style: AppTextStyles.title(color: Colors.blue),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          callLog.contactName,
          style: AppTextStyles.title(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          callLog.phoneNumber,
          style: AppTextStyles.body(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (callLog.isSpam) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCard
                  : AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: AppColors.danger.withValues(alpha: 0.35),
                        blurRadius: 25,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'أُبلِغ عنه كمزعج من قِبل 12 مستخدماً',
                  style: AppTextStyles.subheadline(color: AppColors.danger),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [AppColors.neonPink, AppColors.neonCyan],
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: Material(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Icon(icon, color: Colors.white, size: 28),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppTextStyles.caption(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.caption(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
