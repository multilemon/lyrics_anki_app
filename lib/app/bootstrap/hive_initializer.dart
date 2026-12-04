import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/settings/data/repositories/hive_settings_repository.dart';
import 'package:lyrics_anki_app/features/srs/data/repositories/hive_srs_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';

class HiveInitResult {
  const HiveInitResult({
    this.historyBox,
    this.settingsBox,
    this.srsBox,
  });

  final Box<HistoryItem>? historyBox;
  final Box<dynamic>? settingsBox;
  final Box<SrsCard>? srsBox;
}

class HiveInitializer {
  const HiveInitializer._();

  static const String historyBoxName = 'history_box';

  static Future<HiveInitResult> initialize() async {
    try {
      await Hive.initFlutter();
      Hive
        ..registerAdapter(HistoryItemAdapter())
        ..registerAdapter(VocabAdapter())
        ..registerAdapter(GrammarAdapter())
        ..registerAdapter(KanjiAdapter())
        ..registerAdapter(LyricVerseAdapter())
        ..registerAdapter(SrsCardAdapter());

      final historyBox = await _openBoxWithRecovery<HistoryItem>(
        historyBoxName,
      );
      final settingsBox = await _openBoxWithRecovery<dynamic>(
        HiveSettingsRepository.boxName,
      );
      final srsBox = await _openBoxWithRecovery<SrsCard>(
        HiveSrsRepository.boxName,
      );

      return HiveInitResult(
        historyBox: historyBox,
        settingsBox: settingsBox,
        srsBox: srsBox,
      );
    } on Object catch (e, st) {
      talker.error('Hive initialization failed', e, st);
      return const HiveInitResult();
    }
  }

  static Future<Box<T>?> _openBoxWithRecovery<T>(String name) async {
    try {
      return await Hive.openBox<T>(name);
    } on Object catch (e, st) {
      talker.warning(
        '⚠️ Hive openBox($name) failed. Attempting recovery...',
        e,
        st,
      );
      try {
        await Hive.deleteBoxFromDisk(name);
        return await Hive.openBox<T>(name);
      } on Object catch (e2, st2) {
        talker.critical(
          '🔴 Critical: Failed to recover Hive box $name',
          e2,
          st2,
        );
        return null;
      }
    }
  }
}
