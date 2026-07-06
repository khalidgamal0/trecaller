import 'package:supabase_flutter/supabase_flutter.dart';

import '../shared/domain/entities/contact.dart';

/// Wraps the Supabase RPC `search_contacts_advanced` — an exact mirror of the
/// iOS `HomeViewModel.searchContactsAdvanced` function.
class SearchService {
  SearchService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Invokes the Supabase trigram fuzzy search RPC.
  ///
  /// [query]     — user-typed text (name or number).
  /// [p_country] — ISO country code, e.g. `"SA"`, `"AE"` (optional).
  /// [p_limit]   — max rows to return (default 50).
  Future<List<Contact>> searchContactsAdvanced({
    required String query,
    required String countryId,
    int limit = 50,
  }) async {
    if (query.trim().isEmpty) return [];

    try {
      final response = await _client.rpc(
        'search_contacts_advanced',
        params: {
          'p_query': query,
          'p_country': countryId,
          'p_limit': limit,
        },
      );

      final List<dynamic> rows = response as List<dynamic>;

      return rows.map<Contact>((row) {
        try {
          return Contact.fromJson(row as Map<String, dynamic>);
        } catch (e) {
          print('❌ Error parsing row: $row. Error: $e');
          return Contact(
            id: 'error_${DateTime.now().millisecondsSinceEpoch}',
            name: 'Error parsing contact',
            phoneNumber: '',
          );
        }
      }).toList();
    } catch (e) {
      print('❌ [SearchService] Supabase RPC Error: $e');
      rethrow;
    }
  }
}
