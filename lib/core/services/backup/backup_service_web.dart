import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/providers/hive_provider.dart';
import 'package:lyrics_anki_app/core/services/backup/backup_codec.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:web/web.dart' as web;

class BackupService {
  BackupService._();

  static Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
    try {
      final historyBox = ref.read(historyBoxProvider);
      final settingsBox = ref.read(settingsBoxProvider);
      final srsRepo = ref.read(srsRepositoryProvider);

      final historyList = <Map<String, dynamic>>[];
      if (historyBox != null) {
        for (final item in historyBox.values) {
          historyList.add({
            'songTitle': item.songTitle,
            'artist': item.artist,
            'lyricsSnippet': item.lyricsSnippet,
            'analyzedAt': item.analyzedAt.toIso8601String(),
            'tags': item.tags,
            'targetLanguage': item.targetLanguage,
            'vocabs': item.vocabs.map((v) => v.toJson()).toList(),
            'grammar': item.grammar.map((g) => g.toJson()).toList(),
            'kanji': item.kanji.map((k) => k.toJson()).toList(),
            'youtubeId': item.youtubeId,
            'lyrics': item.lyrics,
          });
        }
      }

      final srsList = [
        for (final card in srsRepo.getAllCards()) card.toJson(),
      ];

      final settingsMap = settingsBox != null
          ? BackupCodec.filterExportableSettings(settingsBox.toMap())
          : <String, dynamic>{};

      final backupData = {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'history': historyList,
        'srsCards': srsList,
        'settings': settingsMap,
      };

      final jsonString = jsonEncode(backupData);
      final bytes = Uint8List.fromList(utf8.encode(jsonString));
      final filename =
          'hanauta_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      await FileSaver.instance.saveFile(
        name: filename,
        bytes: bytes,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup exported and downloaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export backup: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> importBackup(BuildContext context, WidgetRef ref) async {
    try {
      final jsonString = await _pickAndReadJsonFile();
      if (jsonString == null || jsonString.isEmpty) {
        return; // User cancelled
      }

      // Parse & validate all sections in memory BEFORE mutating local boxes.
      final parsed = BackupCodec.parseAndValidate(jsonString);

      final historyBox = ref.read(historyBoxProvider);
      final settingsBox = ref.read(settingsBoxProvider);
      final srsRepo = ref.read(srsRepositoryProvider);

      if (parsed.hasHistoryKey && historyBox != null) {
        await historyBox.clear();
        for (final item in parsed.history) {
          await historyBox.add(item);
        }
      }

      if (parsed.hasSrsCardsKey) {
        await srsRepo.clearAll();
        for (final card in parsed.srsCards) {
          await srsRepo.saveCard(card);
        }
      }

      if (settingsBox != null) {
        for (final entry in parsed.settings.entries) {
          await settingsBox.put(entry.key, entry.value);
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Backup restored successfully! App will reload data.',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on FormatException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import backup: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to import backup: invalid or unreadable file.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<String?> _pickAndReadJsonFile() async {
    final completer = Completer<String?>();
    final input = web.document.createElement('input') as web.HTMLInputElement
      ..type = 'file'
      ..accept = '.json';

    input.onChange.listen((event) {
      final files = input.files;
      if (files == null || files.length == 0) {
        completer.complete(null);
        return;
      }
      final file = files.item(0);
      if (file == null) {
        completer.complete(null);
        return;
      }
      if (file.size > BackupCodec.maxBackupBytes) {
        completer.completeError(
          const FormatException('Backup file exceeds maximum size of 10 MB.'),
        );
        return;
      }
      final reader = web.FileReader()..readAsText(file);
      reader.onLoadEnd.listen((_) {
        completer.complete(reader.result.toString());
      });
    });

    input.click();
    return completer.future;
  }
}
