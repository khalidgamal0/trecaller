/// Firebase / Google keys from `GoogleService-Info.plist` + iOS `SupabaseConfig`.
abstract final class AppConfig {
  static const String appName = 'Manho';
  static const String bundleId = 'com.youssefelbedwehy.manho';

  static const String firebaseApiKey =
      'AIzaSyDfSANBUNAdiXCOUy3k9kLxcJyewWaUeyk';
  static const String firebaseProjectId = 'me-hop';
  static const String firebaseStorageBucket = 'me-hop.firebasestorage.app';
  static const String firebaseMessagingSenderId = '111918636318';
  static const String firebaseIosAppId =
      '1:111918636318:ios:c0e435527a5f2f5eab3d0f';

  /// Android `mobilesdk_app_id` — must match `android/app/google-services.json`.
  static const String firebaseAndroidAppId =
      '1:111918636318:android:eb3d0fc0e435527a5f2f5e';

  /// iOS client ID from plist `CLIENT_ID`.
  static const String googleClientId =
      '111918636318-5hkfhigv6allm1pja4if0hrdjj64csah.apps.googleusercontent.com';

  /// Web client ID — required as `serverClientId` for Firebase Google auth on Android.
  static const String googleWebClientId =
      '111918636318-vs0sb1ucg5e56cb2t2nsl5n6h31ditrc.apps.googleusercontent.com';

  static const String reversedClientId =
      'com.googleusercontent.apps.111918636318-5hkfhigv6allm1pja4if0hrdjj64csah';

  static const String supabaseUrl = 'https://vjmncsleoxserlbrabni.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZqbW5jc2xlb3hzZXJsYnJhYm5pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgyMjgyNTUsImV4cCI6MjA4MzgwNDI1NX0.BwlaBV6peE5SCc-Y3gYdioHkt13HSUPxxNUWl4TouC0';
}
