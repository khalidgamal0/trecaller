import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccessControlService {
  AccessControlService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<bool> isAccessActive() async {
    try {
      final response = await _client.rpc('is_app_enabled');
      debugPrint('--- DEBUG: RPC Response is: $response ---');
      debugPrint('--- DEBUG: Response Type is: ${response.runtimeType} ---');
      return response == true;
    } catch (e) {
      debugPrint('--- DEBUG: RPC Error: $e ---');
      return true;
    }
  }
}
