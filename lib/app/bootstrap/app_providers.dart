import 'package:lyrics_anki_app/app/bootstrap/hive_initializer.dart';
import 'package:lyrics_anki_app/core/providers/hive_provider.dart';
import 'package:lyrics_anki_app/core/services/ai/ai_content_client.dart';
import 'package:lyrics_anki_app/core/services/analytics_service.dart';
import 'package:lyrics_anki_app/features/anki/data/services/anki_export_service_impl.dart';
import 'package:lyrics_anki_app/features/anki/domain/services/i_anki_export_service.dart';
import 'package:lyrics_anki_app/features/lyrics/data/lyrics_repository.dart';
import 'package:lyrics_anki_app/features/lyrics/data/services/song_metadata_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/data/repositories/renshuu_repository_impl.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/settings/data/repositories/hive_settings_repository.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:lyrics_anki_app/features/srs/data/repositories/hive_srs_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

List<Override> buildAppProviderOverrides(HiveInitResult hive) {
  final settingsRepo = hive.settingsBox != null
      ? HiveSettingsRepository(hive.settingsBox!)
      : InMemorySettingsRepository();

  return [
    settingsRepositoryProvider.overrideWithValue(settingsRepo),
    ankiExportServiceProvider.overrideWithValue(AnkiExportServiceImpl()),
    lyricsRepositoryProvider.overrideWith(
      (ref) => LyricsRepository(
        hive.historyBox,
        ref.watch(songMetadataServiceProvider),
        aiClient: ref.watch(aiContentClientProvider),
        analyticsService: ref.watch(analyticsServiceProvider),
      ),
    ),
    renshuuRepositoryProvider.overrideWith(
      (ref) => RenshuuRepositoryImpl(
        RenshuuApiClient(),
        ref.watch(settingsRepositoryProvider),
      ),
    ),
    if (hive.historyBox != null)
      historyBoxProvider.overrideWithValue(hive.historyBox),
    if (hive.settingsBox != null)
      settingsBoxProvider.overrideWithValue(hive.settingsBox),
    if (hive.srsBox != null)
      srsRepositoryProvider.overrideWithValue(
        HiveSrsRepository(hive.srsBox!),
      ),
  ];
}
