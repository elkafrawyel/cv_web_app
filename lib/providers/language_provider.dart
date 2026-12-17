import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/browser/browser.dart';
import '../l10n/site_strings.dart';
import '../theme/app_theme.dart';

/// Follows the browser's language until the visitor picks one.
class LanguageProvider extends ChangeNotifier {
  static const String _preferenceKey = 'language';

  final SharedPreferences _prefs;
  SiteLanguage _language;

  LanguageProvider(this._prefs) : _language = initial(_prefs) {
    _apply();
  }

  /// The saved choice, or the browser's language when it's one the site has.
  static SiteLanguage initial(SharedPreferences prefs) =>
      SiteLanguage.parse(prefs.getString(_preferenceKey)) ??
      SiteLanguage.parse(PlatformDispatcher.instance.locale.languageCode) ??
      SiteLanguage.english;

  SiteLanguage get language => _language;

  Locale get locale => _language.locale;

  SiteStrings get strings => SiteStrings.of(_language);

  /// Switches once the fonts for the new language are in, so the text doesn't change shape after it appears.
  Future<void> select(SiteLanguage language) async {
    if (language == _language) return;
    _language = language;
    _prefs.setString(_preferenceKey, language.code);
    _apply();
    await loadFonts();
    notifyListeners();
  }

  void _apply() {
    useArabicFonts = _language == SiteLanguage.arabic;
    setDocumentLanguage(_language.code);
  }
}
