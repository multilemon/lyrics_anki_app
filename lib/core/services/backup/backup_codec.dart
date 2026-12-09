import 'dart:convert';

import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';

class ParsedBackupData {
  const ParsedBackupData({
    required this.history,
    required this.srsCards,
    required this.settings,
    required this.hasHistoryKey,
    required this.hasSrsCardsKey,
  });

  final List<HistoryItem> history;
  final List<SrsCard> srsCards;
  final Map<String, Object> settings;
  final bool hasHistoryKey;
  final bool hasSrsCardsKey;
}

/// Pure-Dart serializer and validator for backup JSON payloads.
///
/// Validates and constructs all entities in memory before any local storage
/// boxes are mutated, preventing partial data loss on malformed inputs.
class BackupCodec {
  const BackupCodec._();

  static const int maxBackupBytes = 10 * 1024 * 1024; // 10 MB
  static const int maxHistoryItems = 5000;
  static const int maxSrsCards = 50000;

  static final RegExp _youtubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static const Set<String> exportableSettingKeys = {
    'tts_autoplay',
    'user_jlpt_level',
    'app_locale',
    'target_language',
    'export_jlpt_level',
  };

  static bool isValidSettingValue(String key, Object? value) {
    if (key == 'tts_autoplay') {
      return value is bool;
    }
    return exportableSettingKeys.contains(key) && value is String;
  }

  static Map<String, dynamic> filterExportableSettings(
    Map<Object?, Object?> rawSettings,
  ) {
    final filtered = <String, dynamic>{};
    for (final entry in rawSettings.entries) {
      final keyStr = entry.key?.toString();
      if (keyStr != null && isValidSettingValue(keyStr, entry.value)) {
        filtered[keyStr] = entry.value;
      }
    }
    return filtered;
  }

  static ParsedBackupData parseAndValidate(String jsonString) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonString);
    } on Object {
      throw const FormatException('Backup file is not valid JSON.');
    }

    if (decoded is! Map<String, dynamic> || !decoded.containsKey('version')) {
      throw const FormatException('Invalid backup file structure.');
    }

    final hasHistoryKey = decoded.containsKey('history');
    final parsedHistory = <HistoryItem>[];
    if (hasHistoryKey) {
      final rawHistory = decoded['history'];
      if (rawHistory is! List<dynamic>) {
        throw const FormatException('Invalid history section in backup.');
      }
      if (rawHistory.length > maxHistoryItems) {
        throw const FormatException(
          'Backup exceeds maximum allowed history entries.',
        );
      }

      for (final raw in rawHistory) {
        if (raw is! Map<String, dynamic>) {
          throw const FormatException('Malformed history entry in backup.');
        }
        try {
          final item = HistoryItem(
            songTitle: raw['songTitle'] as String? ?? '',
            artist: raw['artist'] as String? ?? '',
            lyricsSnippet: raw['lyricsSnippet'] as String? ?? '',
            analyzedAt:
                DateTime.tryParse(raw['analyzedAt'] as String? ?? '') ??
                DateTime.now(),
            tags:
                (raw['tags'] as List<dynamic>?)?.whereType<String>().toList() ??
                const [],
            targetLanguage: raw['targetLanguage'] as String? ?? 'English',
          );
          item.vocabs =
              (raw['vocabs'] as List<dynamic>?)
                  ?.map((e) => Vocab.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];
          item.grammar =
              (raw['grammar'] as List<dynamic>?)
                  ?.map((e) => Grammar.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];
          item.kanji =
              (raw['kanji'] as List<dynamic>?)
                  ?.map((e) => Kanji.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];

          final rawYoutubeId = raw['youtubeId'];
          if (rawYoutubeId is String &&
              _youtubeIdPattern.hasMatch(rawYoutubeId)) {
            item.youtubeId = rawYoutubeId;
          } else {
            item.youtubeId = null;
          }
          item.lyrics = raw['lyrics'] as String?;
          parsedHistory.add(item);
        } on Object {
          throw const FormatException('Corrupt history item data in backup.');
        }
      }
    }

    final hasSrsCardsKey = decoded.containsKey('srsCards');
    final parsedSrsCards = <SrsCard>[];
    if (hasSrsCardsKey) {
      final rawSrs = decoded['srsCards'];
      if (rawSrs is! List<dynamic>) {
        throw const FormatException('Invalid srsCards section in backup.');
      }
      if (rawSrs.length > maxSrsCards) {
        throw const FormatException(
          'Backup exceeds maximum allowed SRS cards.',
        );
      }

      for (final raw in rawSrs) {
        if (raw is! Map<String, dynamic>) {
          throw const FormatException('Malformed SRS card entry in backup.');
        }
        try {
          parsedSrsCards.add(SrsCard.fromJson(raw));
        } on Object {
          throw const FormatException('Corrupt SRS card data in backup.');
        }
      }
    }

    final parsedSettings = <String, Object>{};
    if (decoded.containsKey('settings')) {
      final rawSettings = decoded['settings'];
      if (rawSettings is! Map<String, dynamic>) {
        throw const FormatException('Invalid settings section in backup.');
      }
      for (final entry in rawSettings.entries) {
        final Object? value = entry.value;
        if (value != null && isValidSettingValue(entry.key, value)) {
          parsedSettings[entry.key] = value;
        }
      }
    }

    return ParsedBackupData(
      history: parsedHistory,
      srsCards: parsedSrsCards,
      settings: parsedSettings,
      hasHistoryKey: hasHistoryKey,
      hasSrsCardsKey: hasSrsCardsKey,
    );
  }
}
