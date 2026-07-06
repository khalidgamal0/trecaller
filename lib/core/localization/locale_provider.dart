import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'appLocale';
  static const _arabic = Locale('ar');
  static const _english = Locale('en');

  @override
  Locale build() => _arabic;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key) ?? 'ar';
    state = code == 'en' ? _english : _arabic;
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }

  Future<void> toggle() async {
    final next = state.languageCode == 'ar' ? _english : _arabic;
    await setLocale(next);
  }

  bool get isArabic => state.languageCode == 'ar';
}
