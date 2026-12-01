import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';

part 'renshuu_sync_result.freezed.dart';

@freezed
abstract class RenshuuSyncProgress with _$RenshuuSyncProgress {
  const factory RenshuuSyncProgress({
    required int completed,
    required int total,
    required String currentLabel,
  }) = _RenshuuSyncProgress;
}

@freezed
abstract class RenshuuSyncResult with _$RenshuuSyncResult {
  const factory RenshuuSyncResult({
    @Default(0) int addedCount,
    @Default(0) int skippedCount,
    @Default(<String>[]) List<String> unmatchedItems,
    @Default(<String>[]) List<String> failedItems,
    RenshuuApiUsage? apiUsage,
  }) = _RenshuuSyncResult;
}
