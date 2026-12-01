import 'package:freezed_annotation/freezed_annotation.dart';

part 'renshuu_destination.freezed.dart';
part 'renshuu_destination.g.dart';

enum RenshuuTermType {
  vocab,
  kanji,
  grammar,
}

enum RenshuuDestinationKind {
  schedule,
  list,
}

@freezed
abstract class RenshuuDestination with _$RenshuuDestination {
  const factory RenshuuDestination({
    required String id,
    required String name,
    required RenshuuTermType termType,
    required RenshuuDestinationKind kind,
    @Default(false) bool isFrozen,
    @Default(0) int termCount,
    String? groupTitle,
  }) = _RenshuuDestination;

  factory RenshuuDestination.fromJson(Map<String, dynamic> json) =>
      _$RenshuuDestinationFromJson(json);
}
