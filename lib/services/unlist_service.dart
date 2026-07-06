import 'package:supabase_flutter/supabase_flutter.dart';

class UnlistService {
  UnlistService._();

  /// Calls the SECURITY DEFINER RPC to delete the contact.
  /// Returns true if a row was actually removed.
  static Future<bool> unlistNumber(String phoneNumber) async {
    // ignore: avoid_print
    print('[Unlist] Calling delete_contact RPC with phone_number="$phoneNumber"');

    final deleted = await Supabase.instance.client.rpc(
      'delete_contact',
      params: {'p_phone_number': phoneNumber},
    );

    // ignore: avoid_print
    print('[Unlist] RPC returned: $deleted');

    return deleted == true;
  }
}
