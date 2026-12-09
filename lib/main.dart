import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/app/app.dart';
import 'package:lyrics_anki_app/app/bootstrap/app_providers.dart';
import 'package:lyrics_anki_app/app/bootstrap/firebase_initializer.dart';
import 'package:lyrics_anki_app/app/bootstrap/hive_initializer.dart';
import 'package:lyrics_anki_app/core/services/logger_service.dart';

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

  runApp(
    ProviderScope(
      observers: [if (!kReleaseMode) talkerRiverpodObserver],
      overrides: buildAppProviderOverrides(hive),
      child: const App(),
    ),
  );
}
