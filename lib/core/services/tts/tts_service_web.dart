import 'package:lyrics_anki_app/core/services/tts_service.dart';
import 'package:web/web.dart' as web;

class WebTtsService implements TtsService {
  const WebTtsService();

  @override
  void speak(String text, {String lang = 'ja-JP'}) {
    try {
      final synth = web.window.speechSynthesis;
      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = lang;
      synth.speak(utterance);
    } on Object catch (_) {
      // Ignore speech synthesis errors on unsupported browsers.
    }
  }
}

TtsService createPlatformTtsService() => const WebTtsService();
