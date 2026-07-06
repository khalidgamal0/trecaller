import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../services/whatsapp_service.dart';
import '../../../../shared/domain/entities/contact.dart';

class ContactDetailSheet extends StatelessWidget {
  const ContactDetailSheet({
    super.key,
    required this.contact,
  });

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Handle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeaderSection(contact: contact),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _DetailField(
                            icon: Icons.phone_outlined,
                            label: 'رقم الهاتف',
                            value: contact.phoneNumber,
                            trailing: _CopyButton(text: contact.phoneNumber),
                          ),
                          const Divider(height: 20),
                          _DetailField(
                            icon: Icons.people_outline,
                            label: 'عدد مرات التسمية',
                            value: '${contact.nameCount}',
                          ),
                          if (contact.matchType != null &&
                              contact.matchType!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _DetailField(
                              icon: Icons.compare_arrows,
                              label: 'نوع التطابق',
                              value: _matchTypeLabel(contact.matchType!),
                            ),
                          ],
                          if (contact.alternativeNames.isNotEmpty) ...[
                            const Divider(height: 20),
                            _DetailField(
                              icon: Icons.alternate_email_outlined,
                              label: 'أسماء بديلة',
                              value: contact.alternativeNames.join('، '),
                            ),
                          ],
                          if (contact.carrier != null &&
                              contact.carrier!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _DetailField(
                              icon: Icons.signal_cellular_alt_outlined,
                              label: 'شبكة الاتصال',
                              value: contact.carrier!,
                            ),
                          ],
                          if (contact.location != null &&
                              contact.location!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _DetailField(
                              icon: Icons.location_on_outlined,
                              label: 'الموقع',
                              value: contact.location!,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _WhatsAppButton(contact: contact),
                    const SizedBox(height: 16),
                    _SpamSection(contact: contact),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _matchTypeLabel(String matchType) {
    switch (matchType) {
      case 'exact_phone':
        return 'تطابق رقم';
      case 'exact_name':
        return 'تطابق اسم';
      case 'fuzzy_name':
        return 'تشابه اسم';
      default:
        return matchType;
    }
  }
}

class _Handle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: contact.isSpam
                ? AppColors.danger.withValues(alpha: 0.1)
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.15),
            child: Text(
              contact.name.isNotEmpty ? contact.name[0] : '?',
              style: AppTextStyles.title(
                color: contact.isSpam
                    ? AppColors.danger
                    : theme.colorScheme.onSurfaceVariant,
              ),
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
                        contact.name,
                        style: AppTextStyles.title2(
                          color: theme.colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (contact.isVerified) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.verified,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  contact.phoneNumber,
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: AppTextStyles.caption(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.subheadline(
              color: theme.colorScheme.onSurface,
              weight: FontWeight.w500,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 6),
          trailing!,
        ],
      ],
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Clipboard.setData(ClipboardData(text: text));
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
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          Icons.copy_rounded,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _WhatsAppButton extends StatelessWidget {
  const _WhatsAppButton({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: const Color(0xFF25D366),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            WhatsAppService.open(
              phoneNumber: contact.phoneNumber,
              context: context,
            );
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'فتح في واتساب',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpamSection extends StatelessWidget {
  const _SpamSection({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                contact.isSpam ? Icons.report_outlined : Icons.shield_outlined,
                size: 18,
                color: contact.isSpam
                    ? AppColors.danger
                    : theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 90,
                child: Text(
                  'التقييم',
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                contact.isSpam
                    ? 'رقم مزعج (${contact.spamReports})'
                    : 'رقم آمن',
                style: AppTextStyles.subheadline(
                  color: contact.isSpam
                      ? AppColors.danger
                      : theme.colorScheme.primary,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: contact.spamScore > 0
                  ? (contact.spamScore.clamp(0, 100) / 100)
                  : 0,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: contact.isSpam
                  ? AppColors.danger
                  : theme.colorScheme.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            contact.spamScore > 0
                ? 'تم الإبلاغ عنه ${contact.spamReports} مرة'
                : 'لا توجد بلاغات',
            style: AppTextStyles.caption(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
