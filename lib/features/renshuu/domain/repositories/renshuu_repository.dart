import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_sync_result.dart';

abstract class RenshuuRepository {
  Future<RenshuuProfile> verifyApiKey(String apiKey);

  Future<List<RenshuuDestination>> fetchDestinations({
    required String apiKey,
    required RenshuuTermType termType,
  });

  Future<Map<RenshuuTermType, List<RenshuuDestination>>> fetchAllDestinations({
    required String apiKey,
  });

  Future<RenshuuDestination> createSchedule({
    required String apiKey,
    required String name,
    required RenshuuTermType termType,
  });

  Future<RenshuuSyncResult> syncVocabs({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Vocab> vocabs,
    void Function(RenshuuSyncProgress progress)? onProgress,
  });

  Future<RenshuuSyncResult> syncKanji({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Kanji> kanjiList,
    void Function(RenshuuSyncProgress progress)? onProgress,
  });

  Future<RenshuuSyncResult> syncGrammar({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Grammar> grammarList,
    void Function(RenshuuSyncProgress progress)? onProgress,
  });
}
