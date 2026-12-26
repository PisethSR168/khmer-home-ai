import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  static const String _prefKey = 'app_locale';
  String _locale = 'en';

  String get locale => _locale;
  bool get isKhmer => _locale == 'km';

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'km' || saved == 'en') {
      _locale = saved!;
      notifyListeners();
    }
  }

  Future<void> setLocale(String lang) async {
    if (lang != 'en' && lang != 'km') return;
    _locale = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang);
  }

  Future<void> toggleLocale() async {
    await setLocale(_locale == 'en' ? 'km' : 'en');
  }
}
