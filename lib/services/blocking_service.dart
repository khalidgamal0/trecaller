import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SpamType {
  auto('auto'),
  manual('manual');

  const SpamType(this.value);
  final String value;
}

class BlockingService {
  BlockingService._();

  static const _channel = MethodChannel(
    'com.youssefelbedwehy.manho/blocker',
  );

  static String sha256Hash(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  static Future<void> reportSpamRemotely(
    String phoneNumber, {
    SpamType spamType = SpamType.manual,
  }) async {
    final hash = sha256Hash(phoneNumber);
    debugPrint('🔍 [SpamReport] phoneNumber="$phoneNumber"');
    debugPrint('🔍 [SpamReport] computedSha256Hash="$hash"');
    debugPrint('🔍 [SpamReport] hash length=${hash.length} bytes=${utf8.encode(phoneNumber).length}');
    debugPrint('🔍 [SpamReport] RPC params: p_phone_hash=$hash, p_phone_number=$phoneNumber, p_spam_type=${spamType.value}');
    try {
      final response = await Supabase.instance.client.rpc(
        'increment_spam_report',
        params: {
          'p_phone_hash': hash,
          'p_phone_number': phoneNumber,
          'p_spam_type': spamType.value,
        },
      );
      debugPrint('✅ [SpamReport] Supabase RPC Success Response: $response');
    } on PostgrestException catch (e) {
      debugPrint('❌ [SpamReport] SUPABASE POSTGREST ERROR CODE: ${e.code}');
      debugPrint('❌ [SpamReport] SUPABASE POSTGREST MESSAGE: ${e.message}');
      debugPrint('❌ [SpamReport] SUPABASE POSTGREST DETAILS: ${e.details}');
      rethrow;
    } catch (e) {
      debugPrint('❌ [SpamReport] Generic Network Error: $e');
      rethrow;
    }
  }

  static Future<void> saveBlockedLocally(String number) async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList('blockedNumbers') ?? [];
    if (!blocked.contains(number)) {
      blocked.add(number);
      await prefs.setStringList('blockedNumbers', blocked);
    }
  }

  static Future<void> removeBlockedLocally(String number) async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList('blockedNumbers') ?? [];
    blocked.remove(number);
    await prefs.setStringList('blockedNumbers', blocked);
  }

  static Future<bool> isBlockedLocally(String number) async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList('blockedNumbers') ?? [];
    return blocked.contains(number);
  }

  static Future<Set<String>> getBlockedNumbers() async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList('blockedNumbers') ?? [];
    return blocked.toSet();
  }

  static Future<void> blockAtOsLevel(String number) async {
    try {
      await _channel.invokeMethod('blockNumber', {'number': number});
    } catch (_) {}
  }

  static Future<void> unblockAtOsLevel(String number) async {
    try {
      await _channel.invokeMethod('unblockNumber', {'number': number});
    } catch (_) {}
  }

  static Future<void> saveReportedLocally(String number) async {
    final prefs = await SharedPreferences.getInstance();
    final spamJson = prefs.getString('spamDatabase') ?? '{}';
    final spamDB = Map<String, int>.from(
      (jsonDecode(spamJson) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toInt())),
    );
    spamDB[number] = (spamDB[number] ?? 0) + 1;
    await prefs.setString('spamDatabase', jsonEncode(spamDB));
  }

  static Future<void> blockAndReport(String number) async {
    debugPrint('🚀 [BlockAndReport] Starting for number="$number"');
    await saveBlockedLocally(number);
    debugPrint('💾 [BlockAndReport] Local block saved');
    await blockAtOsLevel(number);
    debugPrint('📱 [BlockAndReport] OS-level block sent');
    try {
      await reportSpamRemotely(number, spamType: SpamType.auto);
      debugPrint('✅ [BlockAndReport] Remote report completed');
    } catch (e) {
      debugPrint('⚠️ [BlockAndReport] Remote report failed (non-fatal): $e');
    }
  }

  static Future<void> unblock(String number) async {
    debugPrint('🚀 [Unblock] Starting for number="$number"');
    await removeBlockedLocally(number);
    await unblockAtOsLevel(number);
    debugPrint('✅ [Unblock] Completed');
  }

  static Future<int> reportOnly(String number) async {
    debugPrint('🚀 [ReportOnly] Starting for number="$number"');
    await saveReportedLocally(number);
    debugPrint('💾 [ReportOnly] Local report saved');
    try {
      await reportSpamRemotely(number);
      debugPrint('✅ [ReportOnly] Remote report completed');
    } catch (e) {
      debugPrint('⚠️ [ReportOnly] Remote report failed (non-fatal): $e');
    }
    final prefs = await SharedPreferences.getInstance();
    final spamJson = prefs.getString('spamDatabase') ?? '{}';
    final spamDB = Map<String, int>.from(
      (jsonDecode(spamJson) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toInt())),
    );
    final count = spamDB[number] ?? 1;
    debugPrint('📊 [ReportOnly] Final report count=$count');
    return count;
  }
}
