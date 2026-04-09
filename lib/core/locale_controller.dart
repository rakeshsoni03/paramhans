import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider =
    StateNotifierProvider<LocaleController, Locale?>((ref) {
  return LocaleController(null);
});

class LocaleController extends StateNotifier<Locale?> {
  LocaleController([Locale? initial]) : super(initial);

  static const _kLang = 'locale_language';
  static const _kCountry = 'locale_country';

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLang, locale.languageCode);
    if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
      await p.setString(_kCountry, locale.countryCode!);
    } else {
      await p.remove(_kCountry);
    }
  }

  Future<void> useSystemLocale() async {
    state = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_kLang);
    await p.remove(_kCountry);
  }

  static Future<Locale?> readSaved() async {
    final p = await SharedPreferences.getInstance();
    final lang = p.getString(_kLang);
    if (lang == null) return null;
    final country = p.getString(_kCountry);
    return Locale(lang, country);
  }
}
