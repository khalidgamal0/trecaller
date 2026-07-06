import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../services/contact_sync_service.dart';

// ---------------------------------------------------------------------------
// Consent flag — NotifierProvider (Riverpod v3)
// ---------------------------------------------------------------------------

final hasGivenConsentProvider =
    NotifierProvider<_ConsentNotifier, bool>(_ConsentNotifier.new);

class _ConsentNotifier extends Notifier<bool> {
  static const _key = 'hasGivenContactConsent';

  @override
  bool build() {
    // Seed synchronously; async load fires immediately after.
    _loadAsync();
    return false;
  }

  Future<void> _loadAsync() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> grantConsent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
    state = true;
  }

  Future<void> revokeConsent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, false);
    state = false;
  }
}

// ---------------------------------------------------------------------------
// Permissions
// ---------------------------------------------------------------------------

/// Request notification permission (Android 13+ / iOS).
Future<bool> requestNotificationPermission() async {
  final status = await Permission.notification.request();
  return status.isGranted;
}

/// Request contacts read permission.
Future<bool> requestContactsPermission() async {
  final status = await Permission.contacts.request();
  return status.isGranted;
}

// ---------------------------------------------------------------------------
// Sync service singleton
// ---------------------------------------------------------------------------

final contactSyncServiceProvider = Provider<ContactSyncService>(
  (ref) => ContactSyncService(),
);

// ---------------------------------------------------------------------------
// Sync progress — (completed, total), null = idle
// ---------------------------------------------------------------------------

final syncProgressProvider =
    NotifierProvider<_SyncProgressNotifier, (int, int)?>(
        _SyncProgressNotifier.new);

class _SyncProgressNotifier extends Notifier<(int, int)?> {
  @override
  (int, int)? build() => null;

  // ignore: use_setters_to_change_properties
  void update((int, int)? value) => state = value;
}


