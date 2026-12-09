import 'dart:async';

import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:lyrics_anki_app/features/lyrics/presentation/providers/selection_manager.dart';

part 'lyrics_notifier.g.dart';

@Riverpod(keepAlive: true)
class LyricsNotifier extends _$LyricsNotifier {
  @override
  FutureOr<AnalysisResult?> build() {
    return null;
  }

  String? _lastTitle;
  String? _lastArtist;
  String? _lastLanguage;
  String? _lastCustomLyrics;

  Future<void> retry() async {
    if (_lastTitle != null && _lastArtist != null && _lastLanguage != null) {
      await analyzeSong(
        _lastTitle!,
        _lastArtist!,
        _lastLanguage!,
        customLyrics: _lastCustomLyrics,
      );
    }
  }

  Future<AnalysisResult?> analyzeSong(
    String title,
    String artist,
    String language, {
    String? customLyrics,
  }) async {
    _lastTitle = title;
    _lastArtist = artist;
    _lastLanguage = language;
    _lastCustomLyrics = customLyrics;
    state = const AsyncValue.loading();

    final repository = ref.read(lyricsRepositoryProvider);
    AnalysisResult? lastResult;

    try {
      talker.debug('[1/5] Starting analysis...');
      final stream = repository.analyzeSong(
        title,
        artist,
        language,
        customLyrics: customLyrics,
      );

      var yieldCount = 0;
      await for (final result in stream) {
        yieldCount++;
        talker.debug(
          '[2/5] Yield #$yieldCount — '
          'V:${result.vocabs.length} '
          'G:${result.grammar.length} '
          'K:${result.kanji.length}',
        );
        state = AsyncValue.data(result);
        lastResult = result;

        if (result.lyrics.isNotEmpty) {
          _lastCustomLyrics = result.lyrics;
        }
      }

      talker.debug('[3/5] Stream done. Yields: $yieldCount');

      if (lastResult != null) {
        final hasData =
            lastResult.vocabs.isNotEmpty ||
            lastResult.grammar.isNotEmpty ||
            lastResult.kanji.isNotEmpty;

        if (hasData) {
          talker.debug('[4/5] Saving to history...');
          try {
            await repository.saveAnalysisResult(lastResult, language);
            talker.debug('[5/5] Saved.');
          } on Exception catch (saveError, saveSt) {
            talker.warning(
              '[5/5] Save failed (non-fatal)',
              saveError,
              saveSt,
            );
          }
        }
      }

      talker.info(
        '✓ "$title" by "$artist" — '
        'V:${lastResult?.vocabs.length ?? 0} '
        'G:${lastResult?.grammar.length ?? 0} '
        'K:${lastResult?.kanji.length ?? 0}',
      );
      return lastResult;
    } on Object catch (e, st) {
      var reason = e.toString();
      if (e is FormatException) {
        reason = 'JSON Parse Error';
      } else if (e is SongNotFoundException) {
        reason = 'Song not found in LRCLIB';
      } else if (e is ServerOverloadedException) {
        reason = 'Server Overloaded (503)';
      } else if (e is QuotaExceededException) {
        reason = 'Daily Quota Exceeded';
      } else if (e is NotJapaneseLyricsException) {
        reason = 'Song is not primarily Japanese';
      } else if (e is LyricsUnavailableException) {
        reason = 'Lyrics unavailable';
      }

      talker.error('✗ "$title" by "$artist" — $reason', e, st);

      state = AsyncValue.error(e, st);
      return null;
    }
  }

  void loadFromHistory(HistoryItem item) {
    _lastTitle = item.songTitle;
    _lastArtist = item.artist;
    _lastLanguage = item.targetLanguage;
    _lastCustomLyrics = item.lyrics;

    final repo = ref.read(lyricsRepositoryProvider);
    state = AsyncValue.data(
      item.toAnalysisResult(vocabTransform: repo.repairVocabIfNeeded),
    );
  }
}
