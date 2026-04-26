import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SkillConnect — Language Provider
///
/// Manages locale state with persistence via SharedPreferences.

class LanguageProvider extends ChangeNotifier {
  static const String _langKey = 'selected_language';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  /// All supported Indian languages
  static const List<LanguageOption> supportedLanguages = [
    LanguageOption('en', 'English', 'English'),
    LanguageOption('hi', 'हिन्दी', 'Hindi'),
    LanguageOption('mr', 'मराठी', 'Marathi'),
    LanguageOption('ta', 'தமிழ்', 'Tamil'),
    LanguageOption('te', 'తెలుగు', 'Telugu'),
    LanguageOption('kn', 'ಕನ್ನಡ', 'Kannada'),
    LanguageOption('bn', 'বাংলা', 'Bengali'),
    LanguageOption('gu', 'ગુજરાતી', 'Gujarati'),
    LanguageOption('ml', 'മലയാളം', 'Malayalam'),
    LanguageOption('pa', 'ਪੰਜਾਬੀ', 'Punjabi'),
  ];

  /// Load saved language on app startup.
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_langKey);
    if (langCode != null) {
      _locale = Locale(langCode);
      notifyListeners();
    }
  }

  /// Change language and persist.
  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, languageCode);
    notifyListeners();
  }
}

/// Data class for language option display.
class LanguageOption {
  final String code;
  final String nativeName;
  final String englishName;

  const LanguageOption(this.code, this.nativeName, this.englishName);
}
