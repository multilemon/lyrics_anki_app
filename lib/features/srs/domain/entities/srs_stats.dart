import 'package:freezed_annotation/freezed_annotation.dart';

part 'srs_stats.freezed.dart';

@freezed
abstract class SrsStats with _$SrsStats {
  const factory SrsStats({
    @Default(0) int total,
    @Default(0) int due,
    @Default(0) int newCards,
    @Default(0) int suspended,
    @Default(0) int songs,
    @Default(<String, int>{}) Map<String, int> jlpt,
  }) = _SrsStats;
}
