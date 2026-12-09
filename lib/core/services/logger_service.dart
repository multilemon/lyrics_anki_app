import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:talker_riverpod_logger/talker_riverpod_logger.dart';

/// Global talker instance for advanced logging
final Talker talker = TalkerFlutter.init(
  settings: TalkerSettings(
    // Evaluated as `true` in debug analysis, but `false` in release builds.
    // ignore: avoid_redundant_argument_values
    useConsoleLogs: !kReleaseMode,
  ),
);

/// Riverpod Observer to automatically log state changes and errors
final talkerRiverpodObserver = TalkerRiverpodObserver(
  talker: talker,
  settings: const TalkerRiverpodLoggerSettings(
    printProviderAdded: false,
  ),
);
