import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_notifier.g.dart';

@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  static const _key = 'app_locale';

  @override
  Locale build() {
    final saved = ref
        .watch(settingsRepositoryProvider)
        .getNullable<String>(_key);
    if (saved == null || saved.isEmpty) return const Locale('en');

    if (saved.contains('_')) {
      final parts = saved.split('_');
      return Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1]);
    }
    return Locale(saved);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final value = locale.scriptCode != null
        ? '${locale.languageCode}_${locale.scriptCode}'
        : locale.languageCode;
    await ref.read(settingsRepositoryProvider).set<String>(_key, value);
  }
}
