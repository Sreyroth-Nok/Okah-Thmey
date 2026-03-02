import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageCodeKey = 'language_code';
  
  // Supported locales
  static const Locale englishLocale = Locale('en', 'US');
  static const Locale khmerLocale = Locale('km', 'KH');
  
  static const List<Locale> supportedLocales = [
    englishLocale,
    khmerLocale,
  ];

  // Callback for locale changes
  static void Function(Locale)? onLocaleChanged;
  
  // Register a callback for locale changes
  static void registerLocaleChangeCallback(void Function(Locale) callback) {
    onLocaleChanged = callback;
  }

  // Get current locale
  static Locale get currentLocale {
    return _savedLocale ?? englishLocale;
  }
  
  static Locale? _savedLocale;
  
  // Initialize from storage
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageCodeKey);
    if (languageCode != null) {
      _savedLocale = Locale(languageCode);
    }
  }
  
  // Set locale
  static Future<void> setLocale(Locale locale) async {
    _savedLocale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageCodeKey, locale.languageCode);
    
    // Notify listeners
    onLocaleChanged?.call(locale);
  }
  
  // Get language name
  static String getLanguageName(Locale locale) {
    switch (locale.languageCode) {
      case 'km':
        return 'Khmer';
      case 'en':
      default:
        return 'English';
    }
  }
  
  // Check if current locale is Khmer
  static bool get isKhmer => currentLocale.languageCode == 'km';
  
  // Get text direction
  static TextDirection get textDirection {
    return isKhmer ? TextDirection.ltr : TextDirection.ltr;
  }
}
