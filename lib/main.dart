import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/app/app.dart';
import 'package:lyrics_anki_app/app/bootstrap/firebase_initializer.dart';
import 'package:lyrics_anki_app/app/bootstrap/hive_initializer.dart';
import 'package:lyrics_anki_app/core/providers/hive_provider.dart';
import 'package:lyrics_anki_app/core/services/analytics_service.dart';
import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:lyrics_anki_app/features/lyrics/data/lyrics_repository.dart';
import 'package:lyrics_anki_app/features/lyrics/data/services/anki_export_service_impl.dart';
import 'package:lyrics_anki_app/features/lyrics/data/services/song_metadata_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/services/i_anki_export_service.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/data/repositories/renshuu_repository_impl.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/settings/data/repositories/hive_settings_repository.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:lyrics_anki_app/features/srs/data/repositories/hive_srs_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';

void _setupErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    talker.handle(details.exception, details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    talker.handle(error, stack);
    return true;
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _setupErrorHandlers();

  final hive = await HiveInitializer.initialize();
  await FirebaseInitializer.initialize();

  final settingsRepo = hive.settingsBox != null
      ? HiveSettingsRepository(hive.settingsBox!)
      : InMemorySettingsRepository();

  runApp(
    ProviderScope(
      observers: [talkerRiverpodObserver],
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ankiExportServiceProvider.overrideWithValue(AnkiExportServiceImpl()),
        lyricsRepositoryProvider.overrideWith(
          (ref) => LyricsRepository(
            hive.historyBox,
            ref.watch(songMetadataServiceProvider),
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
      ],
      child: const App(),
    ),
  );
}
