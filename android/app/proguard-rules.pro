# Flutter: keep the Flutter engine embedding classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.StatelessWidget { *; }
-keep class io.flutter.StatefulWidget { *; }

# Firebase: keep Firebase & Google Play Services classes
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.auth.** { *; }

# Supabase: keep all Supabase classes (Java/Kotlin side)
-keep class io.supabase.** { *; }
-keep class supabase.** { *; }
-keep class org.postgrest.** { *; }
-keep class org.realtime.** { *; }
-keep class org.storage.** { *; }

# OkHttp3: keep networking classes
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-keep class okio.** { *; }

# Gson: keep Gson serialization classes
-keep class com.google.gson.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Keep platform channel classes
-keep class io.flutter.plugin.common.** { *; }
-keep class io.flutter.plugin.platform.** { *; }

# Keep method channel handlers
-keep class * implements io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }

# Play Core: prevent R8 from stripping Play Core classes
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Flutter: keep deferred components and split application classes
-keep class io.flutter.embedding.android.FlutterPlayStoreSplitApplication { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.PlayStoreDeferredComponentManager { *; }

# General: keep model classes used with JSON serialization
-keep class com.youssefelbedwehy.manho.** { *; }

# AndroidX
-keep class androidx.** { *; }

-keep class io.flutter.** { *; }
-keep class * extends io.flutter.embedding.engine.plugins.FlutterPlugin { *; }
