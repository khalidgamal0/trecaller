import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../services/blocking_service.dart';
import '../../../../services/whatsapp_service.dart';
import '../../../../shared/domain/entities/contact.dart';
import '../../../../shared/widgets/info_card.dart';

class ContactDetailPage extends StatefulWidget {
  const ContactDetailPage({super.key, required this.contact});

  final Contact contact;

  @override
  State<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  late bool _isBlocked;

  @override
  void initState() {
    super.initState();
    _isBlocked = widget.contact.isBlocked;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.contact;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkScaffold : AppColors.offWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          c.name,
          style: AppTextStyles.headline(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _UserInfo(contact: c),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(child: _ActionTile(
                    icon: Icons.phone,
                    label: 'اتصال',
                    color: AppColors.glowGreen,
                    onTap: () async {
                      final uri = Uri(scheme: 'tel', path: c.phoneNumber);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                  )),
                  const SizedBox(width: 20),
                  Expanded(child: _ActionTile(
                    icon: Icons.message,
                    label: 'رسالة',
                    color: Colors.blue,
                    onTap: () async {
                      final uri = Uri(scheme: 'sms', path: c.phoneNumber);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                  )),
                  const SizedBox(width: 20),
                  Expanded(child: _ActionTile(
                    icon: Icons.chat_bubble_outline,
                    label: 'واتساب',
                    color: const Color(0xFF25D366),
                    onTap: () => WhatsAppService.open(
                      phoneNumber: c.phoneNumber,
                      context: context,
                    ),
                  )),
                  const SizedBox(width: 20),
                  Expanded(child: _ActionTile(
                    icon: _isBlocked
                        ? Icons.back_hand_outlined
                        : Icons.back_hand,
                    label: _isBlocked ? 'إلغاء الحظر' : 'حظر',
                    color: _isBlocked ? Colors.grey : AppColors.danger,
                    onTap: () => _toggleBlock(c.phoneNumber),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  if (c.location != null)
                    InfoCard(
                      icon: Icons.location_on,
                      title: 'الموقع',
                      value: c.location!,
                      color: Colors.orange,
                    ),
                  if (c.isSpam) ...[
                    const SizedBox(height: 16),
                    InfoCard(
                      icon: Icons.shield,
                      title: 'بلاغات المزعجة',
                      value: '${c.spamReports} بلاغاً',
                      color: AppColors.danger,
                    ),
                  ],
                  if (_isBlocked) ...[
                    const SizedBox(height: 16),
                    const InfoCard(
                      icon: Icons.back_hand,
                      title: 'الحالة',
                      value: 'محظور',
                      color: Colors.grey,
                    ),
                  ],
                ],
              ),
            ),
            if (!c.isSpam) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Material(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _reportSpam(c.phoneNumber),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.report,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'الإبلاغ كمزعج',
                            style: AppTextStyles.body(color: Colors.orange),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleBlock(String number) async {
    if (_isBlocked) {
      await BlockingService.unblock(number);
      setState(() => _isBlocked = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إلغاء الحظر من النظام')),
        );
      }
    } else {
      await BlockingService.blockAndReport(number);
      setState(() => _isBlocked = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم الحظر على مستوى النظام والتبليغ بنجاح'),
          ),
        );
      }
    }
  }

  Future<void> _reportSpam(String number) async {
    await BlockingService.reportOnly(number);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم الإبلاغ عن الرقم')),
      );
    }
  }
}

class _UserInfo extends StatelessWidget {
  const _UserInfo({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.35),
                      blurRadius: 16,
                      spreadRadius: 3,
                    ),
                  ]
                : [],
          ),
          child: CircleAvatar(
            radius: 50,
            backgroundColor: contact.isSpam
                ? AppColors.danger.withValues(alpha: 0.1)
                : Colors.blue.withValues(alpha: 0.1),
            child: contact.isSpam
                ? const Icon(
                    Icons.warning_amber_rounded,
                    size: 40,
                    color: AppColors.danger,
                  )
                : Text(
                    contact.name.isNotEmpty ? contact.name[0] : '?',
                    style: AppTextStyles.title(color: Colors.blue),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          contact.name,
          style: AppTextStyles.title(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          contact.phoneNumber,
          style: AppTextStyles.body(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (contact.isSpam) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: isDark
                  ? Border.all(
                      color: AppColors.danger.withValues(alpha: 0.5),
                      width: 1.5,
                    )
                  : null,
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: AppColors.danger.withValues(alpha: 0.25),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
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
                Flexible(
                  child: Text(
                    'أُبلِغ عنه كمزعج من قِبل ${contact.spamReports} مستخدماً',
                    style: AppTextStyles.subheadline(color: AppColors.danger),
                    textAlign: TextAlign.center,
                  ),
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
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget tile(Color backgroundColor) {
      return Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(isDark ? 10.5 : 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(isDark ? 10.5 : 12),
          onTap: onTap,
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

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [AppColors.neonPink, AppColors.neonCyan],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: tile(color),
      );
    }

    return tile(color);
  }
}
