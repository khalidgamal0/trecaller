import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';
import '../domain/entities/call_log.dart';

class CallLogRow extends StatelessWidget {
  const CallLogRow({super.key, required this.callLog});

  final CallLog callLog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context)!;
    final displayName = callLog.contactName;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.neonPink.withValues(alpha: 0.2)
                : AppColors.lightCardBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _Avatar(callLog: callLog, displayName: displayName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        style: AppTextStyles.body(
                          weight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (callLog.isSpam) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          l10n.spamLabel,
                          style: AppTextStyles.caption2(color: Colors.white),
                        ),
                      ),
                    ],
                    if (callLog.isBlocked) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.back_hand,
                        size: 12,
                        color: Colors.orange.shade700,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      displayName != callLog.phoneNumber
                          ? callLog.phoneNumber
                          : l10n.noCallerId,
                      style: AppTextStyles.caption(color: secondary),
                    ),
                    if (callLog.type == CallType.missed) ...[
                      Text(' • ', style: AppTextStyles.caption(color: secondary)),
                      Text(
                        l10n.noAnswer,
                        style: AppTextStyles.caption(color: AppColors.danger),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                callLog.timeLabel,
                style: AppTextStyles.caption(color: secondary),
              ),
              if (callLog.durationSeconds > 0) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 10, color: secondary),
                    const SizedBox(width: 2),
                    Text(
                      _formatDuration(callLog.durationSeconds, l10n),
                      style: AppTextStyles.caption2(color: secondary),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_left,
            size: 16,
            color: secondary.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds, AppLocalizations l10n) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (minutes > 0) {
      return '$minutes ${l10n.minutes} $secs ${l10n.seconds}';
    }
    return '$secs ${l10n.seconds}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.callLog, required this.displayName});

  final CallLog callLog;
  final String displayName;

  Color get _glowColor {
    if (callLog.isSpam) return AppColors.danger;
    return switch (callLog.type) {
      CallType.incoming => AppColors.glowGreen,
      CallType.outgoing => AppColors.glowBlue,
      CallType.missed => AppColors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _glowColor.withValues(alpha: 0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: _glowColor.withValues(alpha: 0.1),
              child: callLog.isSpam
                  ? const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.danger,
                    )
                  : Text(
                      displayName.isNotEmpty ? displayName[0] : '?',
                      style: AppTextStyles.title2(color: _glowColor),
                    ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: _typeColor(callLog.type),
              child: Icon(
                _typeIcon(callLog.type),
                size: 10,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _typeColor(CallType type) => switch (type) {
        CallType.incoming => AppColors.glowGreen,
        CallType.outgoing => Colors.blue,
        CallType.missed => AppColors.danger,
      };

  static IconData _typeIcon(CallType type) => switch (type) {
        CallType.incoming => Icons.call_received,
        CallType.outgoing => Icons.call_made,
        CallType.missed => Icons.call_missed,
      };
}
