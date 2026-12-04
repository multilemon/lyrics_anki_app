import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'i_lyrics_repository.g.dart';

abstract interface class IHistoryRepository {
  bool get isReady;

  Future<void> saveToHistory(HistoryItem item);

  List<HistoryItem> getHistory({int limit = 50});

  Stream<List<HistoryItem>> watchHistory();

  Future<void> clearHistory();
}

abstract interface class ILyricsRepository implements IHistoryRepository {
  Stream<AnalysisResult> analyzeSong(
    String songTitle,
    String artist,
    String targetLanguage, {
    String? customLyrics,
  });

  Future<void> saveAnalysisResult(
    AnalysisResult result,
    String targetLanguage,
  );

  Future<AnalysisResult> parseAnalysisResult(String rawResponse);

  List<Vocab> repairVocabIfNeeded(List<Vocab> vocabs);
}

@Riverpod(keepAlive: true)
ILyricsRepository lyricsRepository(Ref ref) {
  throw UnimplementedError('lyricsRepositoryProvider must be overridden');
}

@Riverpod(keepAlive: true)
IHistoryRepository historyRepository(Ref ref) {
  return ref.watch(lyricsRepositoryProvider);
}
