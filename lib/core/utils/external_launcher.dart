import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';

/// Safe cross-platform (iOS & Android) helper for WhatsApp, direct calling,
/// and clipboard actions with Arabic user feedback.
abstract final class ExternalLauncher {
  static Future<void> openWhatsApp({
    required BuildContext context,
    required String phone,
    required String message,
  }) async {
    final cleanPhone = _normalizeKuwaitPhone(phone);
    final uri = Uri.https('wa.me', '/$cleanPhone', <String, String>{
      'text': message,
    });
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح واتساب على هذا الجهاز')),
      );
    }
  }

  static Future<void> callPhone({
    required BuildContext context,
    required String phone,
  }) async {
    final cleanPhone = _normalizeKuwaitPhone(phone);
    final uri = Uri(scheme: 'tel', path: '+$cleanPhone');
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر إجراء الاتصال المباشر')),
      );
    }
  }

  static Future<void> copyText({
    required BuildContext context,
    required String text,
    required String confirmationMessage,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(confirmationMessage)));
    }
  }

  static String _normalizeKuwaitPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith(AppConstants.countryDialCode)) {
      return digits;
    }
    return '${AppConstants.countryDialCode}$digits';
  }
}
