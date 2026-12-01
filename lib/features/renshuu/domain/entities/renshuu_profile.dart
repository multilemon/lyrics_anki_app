import 'package:freezed_annotation/freezed_annotation.dart';

part 'renshuu_profile.freezed.dart';
part 'renshuu_profile.g.dart';

@freezed
abstract class RenshuuApiUsage with _$RenshuuApiUsage {
  const factory RenshuuApiUsage({
    @JsonKey(name: 'calls_today') required int callsToday,
    @JsonKey(name: 'daily_allowance') required int dailyAllowance,
  }) = _RenshuuApiUsage;

  factory RenshuuApiUsage.fromJson(Map<String, dynamic> json) =>
      _$RenshuuApiUsageFromJson(json);
}

@freezed
abstract class RenshuuProfile with _$RenshuuProfile {
  const factory RenshuuProfile({
    required int id,
    @JsonKey(name: 'real_name') required String realName,
    @JsonKey(name: 'adventure_level') @Default(0) int adventureLevel,
    String? kao,
    @JsonKey(name: 'api_usage') RenshuuApiUsage? apiUsage,
  }) = _RenshuuProfile;

  factory RenshuuProfile.fromJson(Map<String, dynamic> json) =>
      _$RenshuuProfileFromJson(json);
}
