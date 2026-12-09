import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'renshuu_settings_notifier.freezed.dart';
part 'renshuu_settings_notifier.g.dart';

@freezed
abstract class RenshuuSettingsState with _$RenshuuSettingsState {
  const factory RenshuuSettingsState({
    String? apiKey,
    String? profileName,
  }) = _RenshuuSettingsState;

  const RenshuuSettingsState._();

  bool get isConnected => apiKey != null && apiKey!.trim().isNotEmpty;

  @override
  String toString() {
    final maskedKey = isConnected ? '[REDACTED]' : 'null';
    return 'RenshuuSettingsState(apiKey: $maskedKey, '
        'profileName: $profileName)';
  }
}

@riverpod
class RenshuuSettingsNotifier extends _$RenshuuSettingsNotifier {
  static const _kApiKeyStorageKey = 'renshuu_api_key';
  static const _kProfileNameStorageKey = 'renshuu_profile_name';

  @override
  RenshuuSettingsState build() {
    final settings = ref.watch(settingsRepositoryProvider);
    final savedKey = settings.getNullable<String>(_kApiKeyStorageKey);
    final savedName = settings.getNullable<String>(_kProfileNameStorageKey);

    return RenshuuSettingsState(
      apiKey: savedKey != null && savedKey.trim().isNotEmpty
          ? savedKey.trim()
          : null,
      profileName: savedName != null && savedName.trim().isNotEmpty
          ? savedName.trim()
          : null,
    );
  }

  Future<RenshuuProfile> connect(String rawApiKey) async {
    final trimmedKey = rawApiKey.trim();
    final repo = ref.read(renshuuRepositoryProvider);
    final profile = await repo.verifyApiKey(trimmedKey);

    final settings = ref.read(settingsRepositoryProvider);
    await settings.set<String>(_kApiKeyStorageKey, trimmedKey);
    await settings.set<String>(_kProfileNameStorageKey, profile.realName);

    state = RenshuuSettingsState(
      apiKey: trimmedKey,
      profileName: profile.realName,
    );

    return profile;
  }

  Future<void> disconnect() async {
    final settings = ref.read(settingsRepositoryProvider);
    await settings.delete(_kApiKeyStorageKey);
    await settings.delete(_kProfileNameStorageKey);

    state = const RenshuuSettingsState();
  }
}
