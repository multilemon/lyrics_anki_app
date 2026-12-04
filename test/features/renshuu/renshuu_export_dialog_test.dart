import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_sync_result.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/widgets/renshuu_export_dialog.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockRenshuuRepository extends Mock implements RenshuuRepository {}

void main() {
  late MockRenshuuRepository mockRepo;
  late InMemorySettingsRepository settingsRepo;

  const vocabDest = RenshuuDestination(
    id: '1',
    name: 'Vocab Schedule',
    termType: RenshuuTermType.vocab,
    kind: RenshuuDestinationKind.schedule,
  );

  final sampleVocabs = [
    Vocab(
      word: '桜',
      reading: 'さくら',
      meaning: 'cherry blossom',
      partOfSpeech: 'Noun',
      jlptV: 'N3',
      jlptK: 'N2',
      context: '',
      nuanceNote: '',
    ),
  ];
  final sampleKanji = [
    Kanji(char: '桜', level: 'N2', meanings: 'cherry', readings: 'さくら'),
  ];
  final sampleGrammar = [
    Grammar(
      point: '〜てみる',
      level: 'N4',
      explanation: 'try doing',
      usage: '食べてみる',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(vocabDest);
    registerFallbackValue(RenshuuTermType.vocab);
  });

  setUp(() async {
    mockRepo = MockRenshuuRepository();
    settingsRepo = InMemorySettingsRepository();
    await settingsRepo.set<String>('renshuu_api_key', 'test-api-key');

    when(
      () => mockRepo.fetchAllDestinations(apiKey: any(named: 'apiKey')),
    ).thenAnswer(
      (_) async => {
        RenshuuTermType.vocab: [vocabDest],
        RenshuuTermType.kanji: const [],
        RenshuuTermType.grammar: const [],
      },
    );
    when(
      () => mockRepo.createSchedule(
        apiKey: any(named: 'apiKey'),
        name: any(named: 'name'),
        termType: any(named: 'termType'),
      ),
    ).thenAnswer((_) async => vocabDest);
    when(
      () => mockRepo.syncVocabs(
        apiKey: any(named: 'apiKey'),
        destination: any(named: 'destination'),
        vocabs: any(named: 'vocabs'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => const RenshuuSyncResult(addedCount: 1));
  });

  Widget buildDialog() {
    return ProviderScope(
      overrides: [
        renshuuRepositoryProvider.overrideWithValue(mockRepo),
        settingsRepositoryProvider.overrideWithValue(settingsRepo),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: RenshuuExportDialog(
            analysis: AnalysisResult(
              vocabs: sampleVocabs,
              grammar: sampleGrammar,
              kanji: sampleKanji,
              song: 'Sakura',
              artist: 'Moriyama',
            ),
            selectedVocabs: sampleVocabs,
            selectedKanji: sampleKanji,
            selectedGrammar: sampleGrammar,
          ),
        ),
      ),
    );
  }

  group('RenshuuExportDialog category selection', () {
    testWidgets('allows choosing only Vocab and skips unchecked categories', (
      tester,
    ) async {
      await tester.pumpWidget(buildDialog());
      await tester.pumpAndSettle();

      // Uncheck Kanji and Grammar.
      await tester.tap(find.text('Kanji (1)'));
      await tester.tap(find.text('Grammar (1)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send to Renshuu'));
      await tester.pumpAndSettle();

      verify(
        () => mockRepo.syncVocabs(
          apiKey: 'test-api-key',
          destination: any(named: 'destination'),
          vocabs: sampleVocabs,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verifyNever(
        () => mockRepo.syncKanji(
          apiKey: any(named: 'apiKey'),
          destination: any(named: 'destination'),
          kanjiList: any(named: 'kanjiList'),
          onProgress: any(named: 'onProgress'),
        ),
      );
      verifyNever(
        () => mockRepo.syncGrammar(
          apiKey: any(named: 'apiKey'),
          destination: any(named: 'destination'),
          grammarList: any(named: 'grammarList'),
          onProgress: any(named: 'onProgress'),
        ),
      );
    });

    testWidgets('disables Send to Renshuu when all categories are unchecked', (
      tester,
    ) async {
      await tester.pumpWidget(buildDialog());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vocabulary (1)'));
      await tester.tap(find.text('Kanji (1)'));
      await tester.tap(find.text('Grammar (1)'));
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Send to Renshuu'),
      );
      expect(button.onPressed, isNull);
    });
  });
}
