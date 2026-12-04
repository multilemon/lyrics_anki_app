import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'srs_service.g.dart';

// dart format off
enum ReviewQuality {
  again(0, 'Again'),
  hard(2, 'Hard'),
  good(3, 'Good'),
  easy(5, 'Easy'),
  ;

  final int value;
  final String label;
  const ReviewQuality(this.value, this.label);
}
// dart format on

// Kept as an interface so alternative SRS schedulers (e.g. FSRS) can be swapped in.
// ignore: one_member_abstracts
abstract interface class SrsScheduler {
  SrsCard calculateNextReview(
    SrsCard card,
    ReviewQuality quality, {
    DateTime? now,
  });
}

class SrsService implements SrsScheduler {
  const SrsService();

  static const double minEaseFactor = 1.3;

  /// Implements the SM-2 Spaced Repetition Algorithm.
  ///
  /// [quality] is 0-5, mapped from Again/Hard/Good/Easy.
  @override
  SrsCard calculateNextReview(
    SrsCard card,
    ReviewQuality quality, {
    DateTime? now,
  }) {
    final q = quality.value;

    var newEaseFactor = card.easeFactor;
    var newInterval = card.interval;
    var newRepetitions = card.repetitions;

    if (q >= 3) {
      if (newRepetitions == 0) {
        newInterval = 1;
      } else if (newRepetitions == 1) {
        newInterval = 6;
      } else {
        newInterval = (newInterval * newEaseFactor).round();
      }

      newRepetitions++;

      newEaseFactor = newEaseFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
      if (newEaseFactor < minEaseFactor) newEaseFactor = minEaseFactor;
    } else {
      newRepetitions = 0;
      newInterval = 1;
    }

    final reviewTime = now ?? DateTime.now();
    return card.copyWith(
      easeFactor: newEaseFactor,
      interval: newInterval,
      repetitions: newRepetitions,
      lastReviewed: reviewTime,
      nextReview: reviewTime.add(Duration(days: newInterval)),
    );
  }
}

@Riverpod(keepAlive: true)
SrsScheduler srsScheduler(Ref ref) => const SrsService();
