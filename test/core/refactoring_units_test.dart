import 'package:flutter_test/flutter_test.dart';
import 'package:lyrics_anki_app/features/anki/domain/services/anki_card_formatter.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/services/lyrics_match_engine.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/selection_manager.dart';
import 'package:lyrics_anki_app/features/renshuu/data/utils/renshuu_term_matcher.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/mappers/study_item_srs_mapper.dart';
import 'package:lyrics_anki_app/features/srs/domain/services/srs_service.dart';

void main() {
  group('StudyItemSrsMapper', () {
    test('preserves vocab context and jlptV when mapping to SrsCard', () {
      final vocab = Vocab(
        word: '桜',
        reading: 'さくら',
        meaning: 'cherry blossom',
        partOfSpeech: 'Noun',
        jlptV: 'N3',
        jlptK: 'N2',
        context: '桜が咲く季節',
        nuanceNote: '',
      );

      final card = vocab.toSrsCard(songTitle: 'Sakura', artist: 'Moriyama');

      expect(card.word, '桜');
      expect(card.reading, 'さくら');
      expect(card.meaning, 'cherry blossom');
      expect(card.context, '桜が咲く季節');
      expect(card.jlptV, 'N3');
      expect(card.songTitle, 'Sakura');
      expect(card.artist, 'Moriyama');
    });
  });

  group('AnkiCardFormatter', () {
    const formatter = AnkiCardFormatter();

    test('honors userLevel for furigana on front consistently', () {
      final vocabs = [
        Vocab(
          word: '猫',
          reading: 'ねこ',
          meaning: 'cat',
          partOfSpeech: 'N',
          jlptV: 'N5',
          jlptK: 'N5',
          context: '',
          nuanceNote: '',
        ),
        Vocab(
          word: '儚い',
          reading: 'はかない',
          meaning: 'fleeting',
          partOfSpeech: 'Adj-i',
          jlptV: 'N1',
          jlptK: 'N1',
          context: '',
          nuanceNote: '',
        ),
      ];

      final notes = formatter.formatNotes(vocabs: vocabs, userLevel: 'N4');

      expect(notes, hasLength(2));
      expect(notes[0].front, '<b>猫</b>');
      expect(notes[1].front, '<b>儚い</b> <small>はかない</small>');
    });
  });

  group('LyricsMatchEngine', () {
    const engine = LyricsMatchEngine();

    test(
      'strips timestamps and resolves overlapping matches longest-first',
      () {
        final cleaned = engine.cleanLyrics('[00:12.34]夜空の星');
        expect(cleaned, '夜空の星');

        final analysis = AnalysisResult(
          vocabs: [
            Vocab(
              word: '夜空',
              reading: 'よぞら',
              meaning: 'night sky',
              partOfSpeech: 'N',
              jlptV: 'N3',
              jlptK: 'N3',
              context: '',
              nuanceNote: '',
            ),
          ],
          grammar: const [],
          kanji: [
            Kanji(char: '夜', level: 'N4', meanings: 'night', readings: 'よる'),
            Kanji(char: '星', level: 'N4', meanings: 'star', readings: 'ほし'),
          ],
          lyrics: '[00:12.34]夜空の星',
        );

        final matches = engine.findMatches(
          cleanedLyrics: cleaned,
          analysis: analysis,
          userJlptLevel: 'none',
        );

        expect(matches, hasLength(2));
        expect(matches[0].item.word, '夜空');
        expect(matches[1].item.word, '星');
      },
    );
  });

  group('RenshuuTermMatcher', () {
    const matcher = RenshuuTermMatcher();

    test('normalizes katakana to hiragana and cleans grammar notation', () {
      expect(matcher.normalizeKana('サクラ'), 'さくら');
      expect(matcher.cleanGrammarQuery('V.てみる (try)'), 'てみる');
    });
  });

  group('InMemorySettingsRepository', () {
    test('returns typed defaults and persists values', () async {
      final repo = InMemorySettingsRepository();
      expect(repo.get<String>('level', 'none'), 'none');
      await repo.set<String>('level', 'N3');
      expect(repo.get<String>('level', 'none'), 'N3');
      await repo.delete('level');
      expect(repo.getNullable<String>('level'), isNull);
    });
  });

  group('SelectionState & SrsService', () {
    test('SelectionState detects level and other selections accurately', () {
      final analysis = AnalysisResult(
        vocabs: [
          Vocab(
            word: '猫',
            reading: 'ねこ',
            meaning: 'cat',
            partOfSpeech: 'N',
            jlptV: 'N5',
            jlptK: 'N5',
            context: '',
            nuanceNote: '',
          ),
          Vocab(
            word: 'スラング',
            reading: 'すらんぐ',
            meaning: 'slang',
            partOfSpeech: 'N',
            jlptV: '',
            jlptK: '',
            context: '',
            nuanceNote: '',
          ),
        ],
        grammar: const [],
        kanji: const [],
      );

      const state = SelectionState(vocabIndices: {0});
      expect(state.isLevelSelected(analysis, 'N5'), isTrue);
      expect(state.isOtherSelected(analysis), isFalse);
      expect(state.isAllSelected(analysis), isFalse);
    });

    test(
      'SrsService calculates deterministic nextReview with injected now',
      () {
        const service = SrsService();
        final fixedNow = DateTime.utc(2026, 12, 2);
        final card = Vocab(
          word: '猫',
          reading: 'ねこ',
          meaning: 'cat',
          partOfSpeech: 'N',
          jlptV: 'N5',
          jlptK: 'N5',
          context: '',
          nuanceNote: '',
        ).toSrsCard(songTitle: 'S', artist: 'A');

        final updated = service.calculateNextReview(
          card,
          ReviewQuality.good,
          now: fixedNow,
        );

        expect(updated.repetitions, 1);
        expect(updated.interval, 1);
        expect(updated.lastReviewed, fixedNow);
        expect(updated.nextReview, fixedNow.add(const Duration(days: 1)));
      },
    );
  });
}
