import 'package:lyrics_anki_app/core/services/tts_service.dart';

class StubTtsService implements TtsService {
  const StubTtsService();

  @override
  void speak(String text, {String lang = 'ja-JP'}) {
    // No-op on non-web platforms.
  }
}

TtsService createPlatformTtsService() => const StubTtsService();
