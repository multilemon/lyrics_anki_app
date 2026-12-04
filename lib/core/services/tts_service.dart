import 'package:lyrics_anki_app/core/services/tts/tts_service_stub.dart'
    if (dart.library.js_interop) 'package:lyrics_anki_app/core/services/tts/tts_service_web.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tts_service.g.dart';

// Kept as an interface for Riverpod DI and test mocking.
// ignore: one_member_abstracts
abstract interface class TtsService {
  void speak(String text, {String lang = 'ja-JP'});
}

@Riverpod(keepAlive: true)
TtsService ttsService(Ref ref) {
  return createPlatformTtsService();
}
