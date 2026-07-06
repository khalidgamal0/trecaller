import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';
import '../domain/entities/contact.dart';

class RecentSearchListView extends StatelessWidget {
  const RecentSearchListView({
    super.key,
    required this.recentSearch,
    required this.onClear,
    this.onContactTap,
    this.onRemoveItem,
  });

  final List<Contact> recentSearch;
  final VoidCallback onClear;
  final void Function(Contact contact)? onContactTap;
  final void Function(Contact contact)? onRemoveItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Row(
            children: [
              Text(
                l10n.recentSearches,
                style: AppTextStyles.headline(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              if (recentSearch.isNotEmpty)
                GestureDetector(
                  onTap: onClear,
                  child: Text(
                    l10n.clearAll,
                    style: AppTextStyles.caption(
                      color: AppColors.danger,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: recentSearch.length,
          itemBuilder: (context, index) {
            final contact = recentSearch[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecentContactCard(
                contact: contact,
                onTap: onContactTap != null ? () => onContactTap!(contact) : null,
                onDelete: onRemoveItem != null
                    ? () => onRemoveItem!(contact)
                    : null,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RecentContactCard extends StatelessWidget {
  const _RecentContactCard({
    required this.contact,
    this.onTap,
    this.onDelete,
  });

  final Contact contact;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  static const _neonColors = [
    AppColors.glowGreen,
    AppColors.neonBlue,
    AppColors.glowYellow,
    AppColors.neonPink,
    AppColors.neonCyan,
  ];

  Color _avatarGlowColor(String id) {
    final hash = id.hashCode;
    return _neonColors[hash.abs() % _neonColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardContent = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.darkSurfaceContainer
                  : contact.isSpam
                      ? AppColors.danger.withValues(alpha: 0.08)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.12),
              border: isDark
                  ? Border.all(
                      color: _avatarGlowColor(contact.id),
                      width: 2,
                    )
                  : null,
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: _avatarGlowColor(contact.id).withAlpha(100),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: contact.isSpam
                ? Icon(Icons.warning_amber_rounded,
                    size: 20, color: AppColors.danger)
                : Text(
                    contact.name.isNotEmpty ? contact.name[0] : '?',
                    style: AppTextStyles.title2(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: AppTextStyles.body(
                    color: theme.colorScheme.onSurface,
                    weight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  contact.phoneNumber,
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.neonPink,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (!isDark) {
      return InkWell(
        onTap: onTap,
        child: cardContent,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [AppColors.neonPink, AppColors.neonCyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(1.5),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12.5),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12.5),
            child: cardContent,
          ),
        ),
      ),
    );
  }
}
