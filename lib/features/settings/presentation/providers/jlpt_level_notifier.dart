import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'jlpt_level_notifier.g.dart';

@riverpod
class JlptLevelNotifier extends _$JlptLevelNotifier {
  static const _key = 'user_jlpt_level';

  @override
  String build() {
    return ref.watch(settingsRepositoryProvider).get<String>(_key, 'none');
  }

  Future<void> setLevel(String level) async {
    state = level;
    await ref.read(settingsRepositoryProvider).set<String>(_key, level);
  }
}
