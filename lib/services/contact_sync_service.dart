import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contact upload pipeline with per-contact country detection,
/// chunked sequential batching, and connectivity-aware retry.
///
/// Each phone number is normalised through [normalizePhone] which
/// handles Arabic→Western digits, strips separators, matches one of
/// 10 Arab nation prefixes, and falls back to the user's context
/// country for local-format numbers.
class ContactSyncService {
  ContactSyncService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const String _uploadedHashesKey = 'uploadedContactHashes';
  static const String _lastUploadDateKey = 'lastContactUploadDate';
  static const int _chunkSize = 25;
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 4);
  static const Duration _contactSpacing = Duration(milliseconds: 200);

  // 10 supported Arab nations: prefix → ISO code
  static const List<_CountryEntry> _countryPrefixes = [
    _CountryEntry('967', 'YE'),
    _CountryEntry('966', 'SA'),
    _CountryEntry('968', 'OM'),
    _CountryEntry('971', 'AE'),
    _CountryEntry('20', 'EG'),
    _CountryEntry('974', 'QA'),
    _CountryEntry('973', 'BH'),
    _CountryEntry('965', 'KW'),
    _CountryEntry('962', 'JO'),
    _CountryEntry('961', 'LB'),
  ];

  static const Map<String, String> _countryToPrefix = {
    'YE': '967', 'SA': '966', 'OM': '968', 'AE': '971',
    'EG': '20',  'QA': '974', 'BH': '973', 'KW': '965',
    'JO': '962', 'LB': '961',
  };

  // Valid local (non-international) starting digit groups per country.
  // The local fallback checks these before applying the country's dial code.
  static const Map<String, List<String>> _localPrefixes = {
    'YE': ['77', '78', '73', '71', '70'],
    'SA': ['5'],
    'OM': ['9', '7'],
    'AE': ['5'],
    'EG': ['1'],
    'QA': ['3', '5', '6', '7'],
    'BH': ['3'],
    'KW': ['5', '6', '9'],
    'JO': ['7'],
    'LB': ['3', '7', '8'],
  };

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Main entry-point — called after consent + contacts permission granted.
  ///
  /// [defaultCountry] — user's context ISO code (e.g. "SA", "EG").
  ///                    Used as fallback when a number has no detectable
  ///                    international prefix.  Defaults to "SA".
  /// [onProgress]     — streams `(completed, total)` for UI progress.
  Future<void> syncContacts({
    String defaultCountry = 'SA',
    void Function(int completed, int total)? onProgress,
  }) async {
    // Resolve authenticated user ID
    final currentUserId = _client.auth.currentUser?.id;
    if (currentUserId == null) {
      debugPrint('[Sync Log] No authenticated user — aborting sync');
      return;
    }

    // 1. Read device contacts
    final deviceContacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: false,
    );

    // 2. Build cleaned list — normalise every phone number
    final List<_CleanedContact> cleaned = [];
    for (final c in deviceContacts) {
      final name = '${c.name.first} ${c.name.last}'.trim();
      if (name.isEmpty) continue;
      for (final phone in c.phones) {
        final normalised = _normalizePhone(
          phone.number,
          defaultCountry: defaultCountry,
        );
        if (normalised.e164.length < 10) continue;
        final hash = sha256Hash(normalised.e164);
        cleaned.add(_CleanedContact(
          name: name,
          phoneNumber: normalised.e164,
          countryCode: normalised.countryCode,
          hash: hash,
        ));
      }
    }

    // 3. Filter already-uploaded
    final prefs = await SharedPreferences.getInstance();
    final uploadedHashes =
        (prefs.getStringList(_uploadedHashesKey) ?? []).toSet();
    final newContacts =
        cleaned.where((c) => !uploadedHashes.contains(c.hash)).toList();

    if (newContacts.isEmpty) {
      onProgress?.call(cleaned.length, cleaned.length);
      return;
    }

    // 4. Chunked sequential upload with per-contact retry
    final total = newContacts.length;
    final totalChunks = (total / _chunkSize).ceil();
    int completed = 0;

    for (int i = 0; i < total; i += _chunkSize) {
      final end = (i + _chunkSize > total) ? total : i + _chunkSize;
      final chunk = newContacts.sublist(i, end);
      final chunkIndex = i ~/ _chunkSize + 1;
      int chunkSuccesses = 0;

      // Connectivity check before each chunk
      if (!await _hasInternetConnection()) {
        debugPrint(
          '[Sync Log] No internet — waiting 5s before chunk $chunkIndex',
        );
        await Future.delayed(const Duration(seconds: 5));
        if (!await _hasInternetConnection()) {
          debugPrint(
            '[Sync Log] Still offline — skipping chunk $chunkIndex',
          );
          completed += chunk.length;
          onProgress?.call(completed, total);
          continue;
        }
      }

      // Process each contact sequentially within the chunk
      for (final contact in chunk) {
        final ok = await _uploadWithRetry(
          contact: contact,
          prefs: prefs,
          uploadedHashes: uploadedHashes,
          userId: currentUserId,
        );
        if (ok) {
          chunkSuccesses++;
        }
        completed++;
        onProgress?.call(completed, total);
        await Future.delayed(_contactSpacing);
      }

      if (chunkSuccesses > 0) {
        debugPrint(
          '[Sync Log] Successfully uploaded batch chunk $chunkIndex of $totalChunks ($chunkSuccesses/${chunk.length} contacts)',
        );
      } else {
        debugPrint(
          '[Sync Log] Batch chunk $chunkIndex of $totalChunks — all ${chunk.length} contacts failed after $_maxRetries retries',
        );
      }
    }

    // 5. Record upload timestamp
    await prefs.setString(
      _lastUploadDateKey,
      DateTime.now().toIso8601String(),
    );
  }

  /// Uploads a single contact with up to [_maxRetries] attempts.
  ///
  /// Returns `true` if the contact was uploaded successfully.
  Future<bool> _uploadWithRetry({
    required _CleanedContact contact,
    required SharedPreferences prefs,
    required Set<String> uploadedHashes,
    required String userId,
  }) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        await _client.rpc(
          'upsert_contact_with_names',
          params: {
            'p_phone_hash': contact.hash,
            'p_phone_number': contact.phoneNumber,
            'p_name': contact.name,
            'p_country': contact.countryCode,
            'p_user_id': userId,
          },
        );

        uploadedHashes.add(contact.hash);
        await prefs.setStringList(
          _uploadedHashesKey,
          uploadedHashes.toList(),
        );
        return true;
      } on PostgrestException catch (e) {
        debugPrint(
          '[Sync Log] Attempt ${attempt + 1}/$_maxRetries failed for ${contact.hash}: $e',
        );
        if (attempt < _maxRetries - 1) {
          await Future.delayed(_retryDelay);
        }
      } catch (e) {
        debugPrint(
          '[Sync Log] Attempt ${attempt + 1}/$_maxRetries failed for ${contact.hash}: $e',
        );
        if (attempt < _maxRetries - 1) {
          await Future.delayed(_retryDelay);
        }
      }
    }
    return false;
  }

  /// Returns `true` when 7+ days have elapsed since last upload, or if the
  /// user has never uploaded.
  Future<bool> shouldUploadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastUploadDateKey);
    if (raw == null) return true;
    final last = DateTime.tryParse(raw);
    if (last == null) return true;
    return DateTime.now().difference(last).inDays >= 7;
  }

  // ---------------------------------------------------------------------------
  // Phone number normalisation — 10 Arab nations
  // ---------------------------------------------------------------------------

  /// Parses [raw] and returns a [_NormalizedPhone] with E.164 string and
  /// detected ISO country code.
  ///
  /// 1. Converts Arabic-Indic digits (٠-٩) to Western digits (0-9).
  /// 2. Strips spaces, hyphens, brackets.
  /// 3. Replaces leading `00` with `+`.
  /// 4. Matches against the 10 supported international prefixes.
  /// 5. If no prefix matches, applies [defaultCountry]'s dial code.
  _NormalizedPhone _normalizePhone(
    String raw, {
    String defaultCountry = 'SA',
  }) {
    // ---- step 1: Arabic → Western digits ----
    var cleaned = raw
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');

    // ---- step 2: strip separators, keep leading + ----
    cleaned = cleaned.replaceAll(RegExp(r'[ \-\–\(\)\[\]\.]'), '');

    // ---- step 3: 00 → + ----
    if (cleaned.startsWith('00')) {
      cleaned = '+${cleaned.substring(2)}';
    }

    // Strip everything except digits and leading +
    final hasPlus = cleaned.startsWith('+');
    var digits = cleaned.replaceAll(RegExp(r'[^\d]'), '');
    if (hasPlus) {
      digits = '+$digits';
    }

    // ---- step 4: match international prefixes ----
    for (final entry in _countryPrefixes) {
      if (digits.startsWith('+${entry.prefix}') ||
          digits.startsWith(entry.prefix)) {
        var local = digits.replaceAll('+', '');
        local = local.substring(entry.prefix.length);
        if (local.startsWith('0')) local = local.substring(1);
        return _NormalizedPhone(
          e164: '+${entry.prefix}$local',
          countryCode: entry.code,
        );
      }
    }

    // ---- step 5: local-format fallback ----
    var local = digits.replaceAll('+', '');
    if (local.startsWith('0')) local = local.substring(1);

    // Scan all 10 nations' local prefix lists.  If the number starts
    // with a recognised pattern (e.g. "78" for Yemen), use that
    // country instead of blindly falling back to [defaultCountry].
    String? detectedCountry;
    String? detectedPrefix;
    for (final entry in _localPrefixes.entries) {
      for (final p in entry.value) {
        if (local.startsWith(p)) {
          detectedCountry = entry.key;
          detectedPrefix = _countryToPrefix[entry.key];
          break;
        }
      }
      if (detectedCountry != null) break;
    }

    if (detectedCountry != null) {
      return _NormalizedPhone(
        e164: '+$detectedPrefix$local',
        countryCode: detectedCountry,
      );
    }

    // No local prefix matched any known country — use the user's
    // context country as the best guess.
    final prefix = _countryToPrefix[defaultCountry] ?? '966';
    debugPrint(
      '[Sync Log] Local number $local did not match any known prefix — '
      'falling back to $defaultCountry',
    );
    return _NormalizedPhone(
      e164: '+$prefix$local',
      countryCode: defaultCountry,
    );
  }

  /// SHA-256 hex string of [input].
  String sha256Hash(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  // ---------------------------------------------------------------------------
  // Connectivity
  // ---------------------------------------------------------------------------

  /// Quick reachability check via DNS lookup.
  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

// ---------------------------------------------------------------------------
// Internal DTOs
// ---------------------------------------------------------------------------

class _CleanedContact {
  const _CleanedContact({
    required this.name,
    required this.phoneNumber,
    required this.countryCode,
    required this.hash,
  });

  final String name;
  final String phoneNumber;
  final String countryCode;
  final String hash;
}

class _NormalizedPhone {
  const _NormalizedPhone({
    required this.e164,
    required this.countryCode,
  });

  final String e164;
  final String countryCode;
}

class _CountryEntry {
  const _CountryEntry(this.prefix, this.code);
  final String prefix;
  final String code;
}
