import 'dart:typed_data';

import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'i_anki_export_service.g.dart';

abstract interface class IAnkiExportService {
  Future<String> generateCsv({
    required String songTitle,
    required String artist,
    List<Vocab> vocabs = const [],
    List<Grammar> grammar = const [],
    List<Kanji> kanji = const [],
    String? userLevel,
  });

  Future<Uint8List> generateApkg({
    required String songTitle,
    required String artist,
    List<Vocab> vocabs = const [],
    List<Grammar> grammar = const [],
    List<Kanji> kanji = const [],
    String? userLevel,
  });
}

@Riverpod(keepAlive: true)
IAnkiExportService ankiExportService(Ref ref) {
  throw UnimplementedError('ankiExportServiceProvider must be overridden');
}
