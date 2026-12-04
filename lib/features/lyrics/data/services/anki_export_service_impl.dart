import 'dart:typed_data';

import 'package:lyrics_anki_app/features/anki/data/services/anki_database_service.dart';
import 'package:lyrics_anki_app/features/anki/data/services/anki_package_service.dart';
import 'package:lyrics_anki_app/features/anki/domain/services/anki_card_formatter.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/services/i_anki_export_service.dart';

class AnkiExportServiceImpl implements IAnkiExportService {
  AnkiExportServiceImpl({
    AnkiCardFormatter formatter = const AnkiCardFormatter(),
    AnkiDatabaseService? databaseService,
    AnkiPackageService? packageService,
  }) : _formatter = formatter,
       _databaseService = databaseService ?? AnkiDatabaseService(),
       _packageService = packageService ?? AnkiPackageService();

  final AnkiCardFormatter _formatter;
  final AnkiDatabaseService _databaseService;
  final AnkiPackageService _packageService;

  @override
  Future<String> generateCsv({
    required String songTitle,
    required String artist,
    List<Vocab> vocabs = const [],
    List<Grammar> grammar = const [],
    List<Kanji> kanji = const [],
    String? userLevel,
  }) async {
    final buffer = StringBuffer();
    final deckName = _formatter.buildDeckName(
      songTitle: songTitle,
      artist: artist,
    );

    buffer
      ..writeln('#deck:$deckName')
      ..writeln('#html:true')
      ..writeln('#separator:Tab');

    final notes = _formatter.formatNotes(
      vocabs: vocabs,
      grammar: grammar,
      kanji: kanji,
      userLevel: userLevel,
    );

    for (final note in notes) {
      buffer.writeln('${note.front}\t${note.back}\t[${note.categoryTag}]');
    }

    return buffer.toString();
  }

  @override
  Future<Uint8List> generateApkg({
    required String songTitle,
    required String artist,
    List<Vocab> vocabs = const [],
    List<Grammar> grammar = const [],
    List<Kanji> kanji = const [],
    String? userLevel,
  }) async {
    final deckName = _formatter.buildDeckName(
      songTitle: songTitle,
      artist: artist,
      userLevel: userLevel,
      includeLevelPrefix: true,
    );

    final notes = _formatter.formatNotes(
      vocabs: vocabs,
      grammar: grammar,
      kanji: kanji,
      userLevel: userLevel,
    );

    final dbBytes = await _databaseService.createDatabase(
      notes: notes,
      deckName: deckName,
    );

    return _packageService.createApkg(databaseBytes: dbBytes);
  }
}
