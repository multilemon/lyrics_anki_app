import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'target_language_notifier.g.dart';

@riverpod
class TargetLanguageNotifier extends _$TargetLanguageNotifier {
  static const _key = 'target_language';

  @override
  String build() {
    return ref.watch(settingsRepositoryProvider).get<String>(_key, 'English');
  }

  Future<void> setLanguage(String language) async {
    state = language;
    await ref.read(settingsRepositoryProvider).set<String>(_key, language);
  }
}
