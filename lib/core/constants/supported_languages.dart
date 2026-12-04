import 'package:flutter/material.dart';

class SupportedLanguage {
  const SupportedLanguage({
    required this.englishName,
    required this.nativeName,
    this.locale,
    this.isTargetLanguage = true,
  });

  final String englishName;
  final String nativeName;
  final Locale? locale;
  final bool isTargetLanguage;

  String get displayLabel => '$nativeName ($englishName)';
}

const List<SupportedLanguage> kSupportedLanguages = [
  SupportedLanguage(
    englishName: 'English',
    nativeName: 'English',
    locale: Locale('en'),
  ),
  SupportedLanguage(
    englishName: 'Japanese',
    nativeName: '日本語',
    locale: Locale('ja'),
    isTargetLanguage: false,
  ),
  SupportedLanguage(
    englishName: 'Spanish',
    nativeName: 'Español',
    locale: Locale('es'),
  ),
  SupportedLanguage(
    englishName: 'Korean',
    nativeName: '한국어',
    locale: Locale('ko'),
  ),
  SupportedLanguage(
    englishName: 'Chinese (Simplified)',
    nativeName: '简体中文',
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ),
  SupportedLanguage(
    englishName: 'Chinese (Traditional)',
    nativeName: '繁體中文',
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ),
  SupportedLanguage(
    englishName: 'Vietnamese',
    nativeName: 'Tiếng Việt',
    locale: Locale('vi'),
  ),
  SupportedLanguage(
    englishName: 'Indonesian',
    nativeName: 'Bahasa Indonesia',
    locale: Locale('id'),
  ),
  SupportedLanguage(
    englishName: 'Thai',
    nativeName: 'ไทย',
    locale: Locale('th'),
  ),
  SupportedLanguage(
    englishName: 'Burmese',
    nativeName: 'မြန်မာ',
    locale: Locale('my'),
  ),
  SupportedLanguage(
    englishName: 'Russian',
    nativeName: 'Русский',
    locale: Locale('ru'),
  ),
  SupportedLanguage(
    englishName: 'Uzbek',
    nativeName: "O'zbekcha",
    locale: Locale('uz'),
  ),
  SupportedLanguage(
    englishName: 'French',
    nativeName: 'Français',
  ),
  SupportedLanguage(
    englishName: 'German',
    nativeName: 'Deutsch',
  ),
];

List<SupportedLanguage> get kUiLanguages =>
    kSupportedLanguages.where((l) => l.locale != null).toList(growable: false);

List<SupportedLanguage> get kTargetLanguages => kSupportedLanguages
    .where((l) => l.isTargetLanguage)
    .toList(growable: false);
