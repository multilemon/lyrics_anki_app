import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_stats.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/services/srs_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'srs_review_notifier.g.dart';

@riverpod
class SrsReviewNotifier extends _$SrsReviewNotifier {
  @override
  List<SrsCard> build() {
    return ref.read(srsRepositoryProvider).getDueCards();
  }

  void refresh() {
    state = ref.read(srsRepositoryProvider).getDueCards();
  }

  Future<void> rateCard(SrsCard card, ReviewQuality quality) async {
    final updatedCard = ref
        .read(srsSchedulerProvider)
        .calculateNextReview(card, quality);
    await _saveAndRemove(updatedCard);
  }

  Future<void> suspendCard(SrsCard card) async {
    await _saveAndRemove(card.copyWith(isSuspended: true));
  }

  Future<void> _saveAndRemove(SrsCard updatedCard) async {
    await ref.read(srsRepositoryProvider).saveCard(updatedCard);
    state = state.where((c) => c.word != updatedCard.word).toList();
  }
}

@riverpod
SrsStats srsStats(Ref ref) {
  final sub = ref.read(srsRepositoryProvider).watchCards().listen((_) {
    ref.invalidateSelf();
  });
  ref.onDispose(sub.cancel);

  return ref.read(srsRepositoryProvider).getStats();
}
