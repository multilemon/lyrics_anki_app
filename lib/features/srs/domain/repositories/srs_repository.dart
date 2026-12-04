import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_stats.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'srs_repository.g.dart';

abstract interface class SrsRepository {
  /// Get all cards that are due for review today.
  List<SrsCard> getDueCards();

  /// Get all cards in the system.
  List<SrsCard> getAllCards();

  /// Update or add a card.
  Future<void> saveCard(SrsCard card);

  /// Delete a card.
  Future<void> deleteCard(String word);

  /// Delete all cards.
  Future<void> clearAll();

  /// Get aggregate SRS stats.
  SrsStats getStats();

  /// Watch for changes in the SRS database.
  Stream<List<SrsCard>> watchCards();
}

@Riverpod(keepAlive: true)
SrsRepository srsRepository(Ref ref) {
  throw UnimplementedError('Override srsRepositoryProvider in ProviderScope');
}
