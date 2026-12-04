import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tts_autoplay_notifier.g.dart';

@riverpod
class TtsAutoplayNotifier extends _$TtsAutoplayNotifier {
  static const _key = 'tts_autoplay';

  @override
  bool build() {
    return ref.watch(settingsRepositoryProvider).get<bool>(_key, false);
  }

  Future<void> setAutoplay(bool value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).set<bool>(_key, value);
  }
}
