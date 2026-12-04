import 'dart:convert';
import 'dart:typed_data';

import 'package:lyrics_anki_app/core/database/database_helper.dart';
import 'package:lyrics_anki_app/features/anki/data/services/anki_collection_config.dart';
import 'package:lyrics_anki_app/features/anki/domain/models/anki_note.dart';
import 'package:sqlite3/common.dart';

class AnkiDatabaseService {
  Future<Uint8List> createDatabase({
    required List<AnkiNote> notes,
    required String deckName,
  }) async {
    final sqlite3 = await getSqlite3();
    final db = sqlite3.openInMemory();
    try {
      db.execute(AnkiCollectionConfig.schemaDdl);

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final modelId = now;
      final deckId = now + 1;

      _insertCollection(db, now, deckId, deckName, modelId);
      _insertNotes(db, notes, modelId, deckId);

      return await exportDatabase(db);
    } finally {
      db.dispose();
    }
  }

  void _insertCollection(
    CommonDatabase db,
    int now,
    int deckId,
    String deckName,
    int modelId,
  ) {
    db.execute(
      'INSERT INTO col VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        1,
        now,
        now,
        now,
        11,
        0,
        0,
        0,
        jsonEncode(<String, dynamic>{}),
        AnkiCollectionConfig.buildModelsJson(
          now: now,
          deckId: deckId,
          modelId: modelId,
        ),
        AnkiCollectionConfig.buildDecksJson(
          now: now,
          deckId: deckId,
          deckName: deckName,
        ),
        AnkiCollectionConfig.buildDeckConfJson(now: now),
        jsonEncode(<String, dynamic>{}),
      ],
    );
  }

  void _insertNotes(
    CommonDatabase db,
    List<AnkiNote> notes,
    int modelId,
    int deckId,
  ) {
    var idCounter = DateTime.now().millisecondsSinceEpoch;

    for (final note in notes) {
      final noteId = idCounter++;
      final cardId = idCounter++;
      final guid = _generateGuid(note.front, noteId);
      final fields = '${note.front}\u001f${note.back}';
      final mod = _timestamp();

      db.execute(
        'INSERT INTO notes VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          noteId,
          guid,
          modelId,
          mod,
          -1,
          ' ${note.tags.join(" ")} ',
          fields,
          note.front,
          0,
          0,
          '',
        ],
      );

      db.execute(
        'INSERT INTO cards VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          cardId,
          noteId,
          deckId,
          0,
          mod,
          -1,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          '',
        ],
      );
    }
  }

  int _timestamp() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  String _generateGuid(String key, int id) {
    return '${key.hashCode.toRadixString(16)}-$id';
  }
}
