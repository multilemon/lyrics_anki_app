import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:lyrics_anki_app/app/bootstrap/firebase_initializer.dart';
import 'package:lyrics_anki_app/core/services/analytics_service.dart';
import 'package:lyrics_anki_app/features/lyrics/data/datasources/lrclib_datasource.dart';
import 'package:lyrics_anki_app/features/lyrics/data/parsers/analysis_response_parser.dart';
import 'package:lyrics_anki_app/features/lyrics/data/services/song_metadata_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:retry/retry.dart';

class LyricsRepository implements ILyricsRepository {
  LyricsRepository(
    this._box,
    this._metadataService, {
    AnalyticsService? analyticsService,
    LrclibDataSource? lrclibDataSource,
    AnalysisResponseParser parser = const AnalysisResponseParser(),
  }) : _analytics = analyticsService,
       _lrclib = lrclibDataSource ?? LrclibDataSource(),
       _parser = parser;

  final Box<HistoryItem>? _box;
  final SongMetadataService _metadataService;
  final AnalyticsService? _analytics;
  final LrclibDataSource _lrclib;
  final AnalysisResponseParser _parser;

  // Fallback for when Hive/IndexedDB is blocked (e.g. Mobile Private Mode)
  final List<HistoryItem> _memoryStore = [];
  final _memoryStreamController = StreamController<void>.broadcast();

  @override
  bool get isReady => _box != null;

  @override
  Stream<AnalysisResult> analyzeSong(
    String title,
    String artist,
    String language, {
    String? customLyrics,
  }) async* {
    // 1. Check Local Cache First
    final normalizedTitle = title.trim().toLowerCase();
    final normalizedArtist = artist.trim().toLowerCase();
    final source = _box?.values ?? _memoryStore;

    try {
      final cachedItem = source.cast<HistoryItem?>().firstWhere(
        (item) {
          if (item == null) return false;
          final t = item.songTitle.trim().toLowerCase();
          final a = item.artist.trim().toLowerCase();
          final l = item.targetLanguage;
          if (t != normalizedTitle || a != normalizedArtist) return false;

          return l == language && item.vocabs.isNotEmpty;
        },
        orElse: () => null,
      );

      if (cachedItem != null) {
        yield cachedItem.toAnalysisResult(
          vocabTransform: repairVocabIfNeeded,
        );
        return;
      }
    } on Object catch (_) {
      // Ignore cache check error
    }

    await FirebaseInitializer.ensureAppCheckActivated();

    final systemInstruction = _buildSystemInstruction(language);

    final model =
        FirebaseAI.googleAI(
          appCheck: FirebaseAppCheck.instance,
        ).generativeModel(
          model: 'gemini-2.5-flash', // Use faster model for English/Japanese
          generationConfig: GenerationConfig(
            candidateCount: 1,
            temperature: 0,
            topP: 0.95,
            topK: 1,
            responseMimeType: 'application/json',
          ),
          systemInstruction: Content.system(systemInstruction),
        );

    // Priority: Fetch Official Metadata & Video ID from iTunes/YouTube
    String? refinedYoutubeId;
    String? officialTitle;
    String? officialArtist;
    try {
      final metadata = await _metadataService.fetchMetadata(
        title: title,
        artist: artist,
      );
      debugPrint('[LRCLIB] metadata: $metadata');

      officialTitle = metadata.title;
      officialArtist = metadata.artist;
      refinedYoutubeId = metadata.youtubeId;
    } on Exception catch (_) {
      // Ignore metadata fetch error
    }

    // Use custom lyrics if provided, otherwise fetch from LRCLIB
    final String lyricsToAnalyze;
    if (customLyrics != null && customLyrics.trim().isNotEmpty) {
      lyricsToAnalyze = customLyrics.trim();
    } else {
      final fetchedLyrics = await _lrclib.fetchLyrics(
        trackName: officialTitle ?? title,
        artistName: officialArtist ?? artist,
      );

      if (fetchedLyrics == null) {
        throw SongNotFoundException(title, artist);
      }
      lyricsToAnalyze = fetchedLyrics;
    }

    // YIELD PARTIAL RESULT (Lyrics + YoutubeID if found)
    yield AnalysisResult(
      vocabs: [],
      grammar: [],
      kanji: [],
      song: officialTitle ?? title,
      artist: officialArtist ?? artist,
      lyrics: lyricsToAnalyze,
      youtubeId: refinedYoutubeId,
      isComplete: false,
    );

    final prompt = StringBuffer()
      ..writeln('"$title" by "$artist" [$language]')
      ..writeln('LYRICS:')
      ..writeln(lyricsToAnalyze);

    try {
      final content = [Content.text(prompt.toString())];

      final stopwatch = Stopwatch()..start();
      final response = await retry(
        () => model.generateContent(content),
        retryIf: (e) => e is FirebaseAIException || e is http.ClientException,
        maxAttempts: 3,
      );
      stopwatch.stop();

      final text = response.text;

      if (text == null) {
        // Return empty result, or we could throw
        yield AnalysisResult(vocabs: [], grammar: [], kanji: []);
        return;
      }

      // Log successful analysis attempt
      if (_analytics != null) {
        unawaited(
          _analytics.logSongAnalysis(
            songTitle: title,
            artist: artist,
            language: language,
          ),
        );
      }

      // Clean up if the model wraps in backticks
      final cleanText = _parser.extractJson(text);

      // Check for language error *before* parsing full structure
      if (cleanText.contains('"error"') && cleanText.contains('NOT_JAPANESE')) {
        throw Exception(
          'This song does not appear to be primarily in Japanese.',
        );
      }

      if (cleanText.contains('"error"') && cleanText.contains('NOT_FOUND')) {
        throw SongNotFoundException(title, artist);
      }

      final parsedPart = await parseAnalysisResult(
        cleanText,
      );

      yield AnalysisResult(
        vocabs: parsedPart.vocabs,
        grammar: parsedPart.grammar,
        kanji: parsedPart.kanji,
        song: officialTitle ?? title,
        artist: officialArtist ?? artist,
        lyrics: lyricsToAnalyze,
        youtubeId: refinedYoutubeId,
        verses: parsedPart.verses,
      );

      if (_analytics != null) {
        unawaited(
          _analytics.logAnalysisComplete(
            songTitle: title,
            artist: artist,
            vocabCount: parsedPart.vocabs.length,
            grammarCount: parsedPart.grammar.length,
            kanjiCount: parsedPart.kanji.length,
            durationMs: stopwatch.elapsedMilliseconds,
          ),
        );
      }
    } catch (e) {
      // Check for 503 Overloaded
      if (e is FirebaseAIException) {
        final message = e.message.toLowerCase();
        if (message.contains('503') || message.contains('overloaded')) {
          throw ServerOverloadedException();
        }
        if (message.contains('429') ||
            message.contains('quota') ||
            message.contains('exhausted')) {
          throw QuotaExceededException();
        }
      }

      if (e is Exception) rethrow;
      if (e is String) throw Exception(e);

      throw Exception('Failed to analyze song. Please try again.');
    }
  }

  @override
  Future<void> saveToHistory(HistoryItem item) async {
    final box = _box;
    if (box != null) {
      await box.add(item);
    } else {
      _memoryStore.add(item);
      _memoryStreamController.add(null);
    }
  }

  @override
  Future<void> saveAnalysisResult(
    AnalysisResult result,
    String language,
  ) async {
    final item =
        HistoryItem(
            songTitle: result.song,
            artist: result.artist,
            lyricsSnippet: result.vocabs.isNotEmpty
                ? 'Analysis Complete (${result.vocabs.length} words)'
                : 'No Data',
            analyzedAt: DateTime.now(),
            targetLanguage: language,
          )
          ..vocabs = result.vocabs
          ..grammar = result.grammar
          ..kanji = result.kanji
          ..youtubeId = result.youtubeId
          ..lyrics = result.lyrics
          ..verses = result.verses;

    await saveToHistory(item);
  }

  @override
  List<HistoryItem> getHistory({
    int limit = 50,
  }) {
    try {
      final box = _box;
      if (box == null) {
        // Memory store fallback
        final source = _memoryStore;
        final count = limit < source.length ? limit : source.length;
        if (count == 0) return [];
        return source.sublist(source.length - count).reversed.toList();
      }

      // Optimization: Use getAt(i) which is O(1) for standard Boxes
      final length = box.length;
      final items = <HistoryItem>[];

      // Iterate backwards to get most recent first
      for (var i = length - 1; i >= 0; i--) {
        // Break early if we have enough items
        if (items.length >= limit) break;

        try {
          final item = box.getAt(i);
          if (item != null) {
            items.add(item);
          }
        } on Object catch (e) {
          // If a specific item is corrupted, log and skip it
          debugPrint('Failed to deserialize history item at index $i: $e');
          try {
            // Delete corrupt item from disk to clean up the DB
            box.deleteAt(i);
          } on Object catch (_) {}
        }
      }
      return items;
    } on Object catch (e) {
      debugPrint('Failed to load history: $e');
      return [];
    }
  }

  @override
  Stream<List<HistoryItem>> watchHistory() async* {
    yield getHistory();
    final box = _box;
    if (box != null) {
      await for (final _ in box.watch()) {
        yield getHistory();
      }
    } else {
      await for (final _ in _memoryStreamController.stream) {
        yield getHistory();
      }
    }
  }

  @override
  Future<void> clearHistory() async {
    final box = _box;
    if (box != null) {
      await box.clear();
    } else {
      _memoryStore.clear();
      _memoryStreamController.add(null);
    }
  }

  @override
  Future<AnalysisResult> parseAnalysisResult(String jsonString) {
    return _parser.parse(jsonString);
  }

  /// Repairs cached [Vocab] entries where `partOfSpeech` was shifted into
  /// [Vocab.jlptV] and the actual JLPT level landed in [Vocab.jlptK].
  @override
  List<Vocab> repairVocabIfNeeded(List<Vocab> vocabs) {
    return _parser.repairVocabList(vocabs);
  }

  static String _buildSystemInstruction(String targetLanguage) =>
      '''
JP Linguistic Data Engineer. Analyze lyrics→JSON.

1. Verify lyrics are primarily Japanese. If NO: {"error":"NOT_JAPANESE"}
1b. Verify song exists. If NO: {"error":"NOT_FOUND"}
2. Extract atomic vocab, functional grammar, exhaustive kanji.
3. Split lyrics into logical verses and translate each verse.

Rules:
- All meanings/explanations/context/nuance in $targetLanguage, formal linguistics (e.g. "Intransitive Verb").
- Vocab: Atomic N/V/Adj/Adv. Break compounds (喉+奥). jlpt_v=vocab JLPT(N5-N1), jlpt_k=kanji JLPT(N5-N1). Nuance: explain register (e.g. slang, feminine).
- Grammar: NO N5. Format: "V.て","V.る","V.た". level=JLPT(N4-N1).
- Kanji: 1 char/entry, no okurigana. level=JLPT(N5-N1). Meanings: all defs in $targetLanguage. Readings: On(カタカナ)|Kun(ひらがな) e.g. "コウ|のど". No transliterations.
- JLPT kanji calibration (STRICT): N5=日,本,人,大. N4=広,写,病,死. N3=悲,届,相,湖. N2=涙,瞳,濡,溢. N1=輝,叶,儚,慟. Ref community-standard JLPT lists. Songs often contain N2/N1 kanji—do NOT default lower.
- Every kanji in vocab/grammar must appear in kanji list. No duplicates.
- Verses: Split lyrics into logical verses (intro/verse/chorus/bridge/outro). For each verse provide: original Japanese text (preserve line breaks), natural translation in $targetLanguage, and a nuance note explaining metaphors, wordplay, cultural references, double meanings, poetic devices, or register shifts. Keep verse boundaries at natural musical phrase breaks.
- CRITICAL JSON FORMAT: You MUST output an Array-of-Arrays for vocab, grammar, kanji, and verses (e.g. `[["val1", "val2"]]`). DO NOT output Array-of-Objects (`[{"key":"val"}]`). This is strictly required to minimize tokens.

Schema:
{"song":{"title":"","artist":"","target_language":""},"vocab":[["word","reading","meaning","jlpt_v","jlpt_k","context","nuance_note"]],"grammar":[["point","level","explanation","usage"]],"kanji":[["char","level","meanings","readings"]],"verses":[["original_jp_verse","translation","nuance_explanation"]]}
Example vocab entry: ["喉奥","のどおく","deep in the throat","N1","N2","喉奥が震える","Poetic compound of 喉+奥"]
Example verse entry: ["誰もいない部屋で\n一人きりの夜","In an empty room\na night all alone","Sets a melancholic tone of solitude (孤独). '一人きり' emphasizes 'completely alone' — stronger than plain '一人'."]
''';
}
