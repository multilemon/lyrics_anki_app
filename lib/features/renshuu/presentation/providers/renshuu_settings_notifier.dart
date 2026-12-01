import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lyrics_anki_app/core/providers/hive_provider.dart';
import 'package:lyrics_anki_app/features/renshuu/data/repositories/renshuu_repository_impl.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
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
}

@riverpod
class RenshuuSettingsNotifier extends _$RenshuuSettingsNotifier {
  static const _kApiKeyStorageKey = 'renshuu_api_key';
  static const _kProfileNameStorageKey = 'renshuu_profile_name';

  @override
  RenshuuSettingsState build() {
    final box = ref.watch(settingsBoxProvider);
    final savedKey = box?.get(_kApiKeyStorageKey);
    final savedName = box?.get(_kProfileNameStorageKey);

    return RenshuuSettingsState(
      apiKey: savedKey is String && savedKey.trim().isNotEmpty
          ? savedKey.trim()
          : null,
      profileName: savedName is String && savedName.trim().isNotEmpty
          ? savedName.trim()
          : null,
    );
  }

  Future<RenshuuProfile> connect(String rawApiKey) async {
    final trimmedKey = rawApiKey.trim();
    final repo = ref.read(renshuuRepositoryProvider);
    final profile = await repo.verifyApiKey(trimmedKey);

    final box = ref.read(settingsBoxProvider);
    await box?.put(_kApiKeyStorageKey, trimmedKey);
    await box?.put(_kProfileNameStorageKey, profile.realName);

    state = RenshuuSettingsState(
      apiKey: trimmedKey,
      profileName: profile.realName,
    );

    return profile;
  }

  Future<void> disconnect() async {
    final box = ref.read(settingsBoxProvider);
    await box?.delete(_kApiKeyStorageKey);
    await box?.delete(_kProfileNameStorageKey);

    state = const RenshuuSettingsState();
  }
}
