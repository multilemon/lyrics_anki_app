import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:http/http.dart' as http;
import 'package:lyrics_anki_app/app/bootstrap/firebase_initializer.dart';
import 'package:retry/retry.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_content_client.g.dart';

/// Swappable abstraction over generative AI text requests.
// ignore: one_member_abstracts
abstract interface class AiContentClient {
  Future<String?> generateText({
    required String prompt,
    String model = 'gemini-2.5-flash',
    String? systemInstruction,
    String? responseMimeType,
    bool enableGoogleSearch = false,
  });
}

class FirebaseAiContentClient implements AiContentClient {
  const FirebaseAiContentClient();

  @override
  Future<String?> generateText({
    required String prompt,
    String model = 'gemini-2.5-flash',
    String? systemInstruction,
    String? responseMimeType,
    bool enableGoogleSearch = false,
  }) async {
    await FirebaseInitializer.ensureAppCheckActivated();

    final generativeModel =
        FirebaseAI.googleAI(
          appCheck: FirebaseAppCheck.instance,
        ).generativeModel(
          model: model,
          tools: enableGoogleSearch ? [Tool.googleSearch()] : null,
          generationConfig: GenerationConfig(
            candidateCount: 1,
            temperature: 0,
            topP: responseMimeType != null ? 0.95 : null,
            topK: responseMimeType != null ? 1 : null,
            responseMimeType: responseMimeType,
          ),
          systemInstruction: systemInstruction != null
              ? Content.system(systemInstruction)
              : null,
        );

    final content = [Content.text(prompt)];
    final response = await retry(
      () => generativeModel.generateContent(content),
      retryIf: (e) => e is FirebaseAIException || e is http.ClientException,
      maxAttempts: 3,
    );
    return response.text;
  }
}

@Riverpod(keepAlive: true)
AiContentClient aiContentClient(Ref ref) {
  return const FirebaseAiContentClient();
}
