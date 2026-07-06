import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/domain/entities/contact.dart';

class ContactResultTile extends StatelessWidget {
  const ContactResultTile({
    super.key,
    required this.contact,
    required this.onTap,
  });

  final Contact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final tile = Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 0,
      color: theme.colorScheme.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _Avatar(contact: contact),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            contact.name,
                            style: AppTextStyles.body(
                              weight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (contact.isVerified) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                        if (contact.isSpam) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'مزعج',
                              style: AppTextStyles.caption2(
                                color: theme.colorScheme.surface,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: isDark
                          ? AppColors.neonPink.withValues(alpha: 0.15)
                          : Colors.transparent,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          contact.phoneNumber,
                          style: AppTextStyles.caption(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (contact.carrier != null &&
                            contact.carrier!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              contact.carrier!,
                              style: AppTextStyles.caption2(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _MatchTypeBadge(matchType: contact.matchType),
              const SizedBox(width: 4),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: contact.phoneNumber),
                  );
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ الرقم'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!isDark) return tile;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.neonGradient,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(1.5),
      child: tile,
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget avatar;
    if (contact.isSpam) {
      avatar = CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.danger.withValues(alpha: 0.1),
        child: const Icon(
          Icons.warning_amber_rounded,
          color: AppColors.danger,
          size: 20,
        ),
      );
    } else {
      avatar = CircleAvatar(
        radius: 20,
        backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.05),
        child: Text(
          contact.name.isNotEmpty ? contact.name[0] : '?',
          style: AppTextStyles.title2(color: theme.colorScheme.onSurface),
        ),
      );
    }

    final glowColor = AppColors.glowFor(contact.matchType);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: avatar,
    );
  }
}

class _MatchTypeBadge extends StatelessWidget {
  const _MatchTypeBadge({this.matchType});

  final String? matchType;

  @override
  Widget build(BuildContext context) {
    if (matchType == null || matchType!.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    Color bg;
    String label;

    switch (matchType) {
      case 'exact_phone':
        bg = theme.colorScheme.primary.withValues(alpha: 0.12);
        label = 'رقم';
        break;
      case 'exact_name':
        bg = theme.colorScheme.primary.withValues(alpha: 0.12);
        label = 'اسم';
        break;
      case 'fuzzy_name':
        bg = theme.colorScheme.error.withValues(alpha: 0.12);
        label = 'مشابه';
        break;
      default:
        bg = theme.colorScheme.surfaceContainerHighest;
        label = matchType!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption2(color: theme.colorScheme.onSurface),
      ),
    );
  }
}
