import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../services/whatsapp_service.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../../shared/domain/entities/contact.dart';

/// UI-only — mirrors iOS `ContactPickerView`.
class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'اختيار جهة اتصال',
          style: AppTextStyles.headline(
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(
              'إلغاء',
              style: AppTextStyles.body(color: accentColor),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: isDark
                ? Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        colors: AppColors.neonGradient,
                      ),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: _searchContent(context, isDark: isDark),
                  )
                : _searchContent(context, isDark: isDark),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: DummyData.pickerContacts.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 72,
                color: isDark
                    ? AppColors.neonPink.withValues(alpha: 0.15)
                    : AppColors.lightCardBorder,
              ),
              itemBuilder: (context, index) {
                return _ContactPickerRow(
                  contact: DummyData.pickerContacts[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchContent(BuildContext context, {required bool isDark}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceContainer : AppColors.systemGray6,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'البحث في جهات الاتصال',
                hintStyle: AppTextStyles.body(
                  color:
                      Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactPickerRow extends StatelessWidget {
  const _ContactPickerRow({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return ListTile(
      onTap: () {
        WhatsAppService.open(
          phoneNumber: contact.phoneNumber,
          context: context,
        );
      },
      leading: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: CircleAvatar(
          radius: 20,
          backgroundColor: accentColor.withValues(alpha: 0.12),
          child: Text(
            contact.name.isNotEmpty ? contact.name[0] : '?',
            style: AppTextStyles.body(
              weight: FontWeight.w600,
              color: accentColor,
            ),
          ),
        ),
      ),
      title: Text(
        contact.name,
        style: AppTextStyles.body(
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        contact.phoneNumber,
        style: AppTextStyles.caption(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
