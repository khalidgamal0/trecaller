import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../shared/domain/entities/spam_dashboard_model.dart';

class SpamService {
  SpamService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<SpamDashboardModel> fetchDashboard() async {
    try {
      final response = await _client.rpc('get_spam_dashboard_data');

      debugPrint('📡 [SpamService] raw response type=${response.runtimeType} value=$response');

      if (response is List) {
        debugPrint('📡 [SpamService] response is a List of ${response.length} items');
        if (response.isNotEmpty && response.first is Map<String, dynamic>) {
          return SpamDashboardModel.fromJson(response.first as Map<String, dynamic>);
        }
        debugPrint('⚠️ [SpamService] List is empty or first item not a map');
        return SpamDashboardModel.empty();
      }

      if (response is Map<String, dynamic>) {
        return SpamDashboardModel.fromJson(response);
      }

      debugPrint('⚠️ [SpamService] Unexpected response type: ${response.runtimeType}');
      return SpamDashboardModel.empty();
    } on PostgrestException catch (e) {
      debugPrint('❌ [SpamService] PostgrestException code=${e.code} message=${e.message} details=${e.details}');
      rethrow;
    } catch (e) {
      debugPrint('❌ [SpamService] Error: $e');
      rethrow;
    }
  }
}
