import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

class WhatsAppService {
  WhatsAppService._();

  static String sanitizePhoneNumber(String raw) {
    var number = raw.trim();
    if (number.startsWith('+')) {
      number = number.substring(1);
    } else if (number.startsWith('00')) {
      number = number.substring(2);
    }
    number = number.replaceAll(RegExp(r'[\s\-\(\)\[\]\.]'), '');
    return number;
  }

  static Future<void> open({
    required String phoneNumber,
    required BuildContext context,
  }) async {
    final sanitized = sanitizePhoneNumber(phoneNumber);
    final uri = Uri.parse('https://wa.me/$sanitized');

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.whatsappNotInstalled),
          ),
        );
      }
    }
  }
}
