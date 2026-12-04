import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/anki/domain/models/anki_note.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';

class AnkiCardFormatter {
  const AnkiCardFormatter();

  String buildDeckName({
    required String songTitle,
    required String artist,
    String? userLevel,
    bool includeLevelPrefix = false,
  }) {
    final levelPrefix =
        includeLevelPrefix && userLevel != null && userLevel.isNotEmpty
        ? '[$userLevel] '
        : '';
    return 'HanaUta::$levelPrefix${songTitle.replaceAll(':', ' ')} - $artist';
  }

  List<AnkiNote> formatNotes({
    List<Vocab> vocabs = const [],
    List<Grammar> grammar = const [],
    List<Kanji> kanji = const [],
    String? userLevel,
  }) {
    final userLevelWeight = getJlptDifficultyWeight(userLevel);
    final notes = <AnkiNote>[];

    for (final item in vocabs) {
      final itemLevelWeight = getJlptDifficultyWeight(item.jlptV);
      final showReading = itemLevelWeight > userLevelWeight;
      final escapedWord = '<b>${_escape(item.word)}</b>';
      final front = showReading
          ? '$escapedWord <small>${_escape(item.reading)}</small>'
          : escapedWord;

      final backBuffer = StringBuffer()
        ..write('${_escape(item.reading)}<br>')
        ..write('${_escape(item.meaning)}<br>')
        ..write(item.jlptV.isNotEmpty ? '[${_escape(item.jlptV)}] ' : '')
        ..write('<small>${_escape(item.context)}</small>');

      if (item.nuanceNote.isNotEmpty) {
        backBuffer.write('<br>[${_escape(item.nuanceNote)}]');
      }

      notes.add(
        AnkiNote(
          front: front,
          back: backBuffer.toString(),
          categoryTag: 'Vocab',
          tags: ['Vocab', if (item.jlptV.isNotEmpty) item.jlptV],
        ),
      );
    }

    for (final item in grammar) {
      final front = '<b>${_escape(item.point)}</b>';
      final back =
          '${item.level.isNotEmpty ? "[${_escape(item.level)}] " : ""}'
          '${_escape(item.explanation)}<br>'
          'Usage: ${_escape(item.usage)}';

      notes.add(
        AnkiNote(
          front: front,
          back: back,
          categoryTag: 'Grammar',
          tags: ['Grammar', if (item.level.isNotEmpty) item.level],
        ),
      );
    }

    for (final item in kanji) {
      final front = '<b>${_escape(item.char)}</b>';
      final backBuffer = StringBuffer()
        ..write('Meanings: ${_escape(item.meanings)}<br>')
        ..write('Readings: ${_escape(item.readings)}');

      if (item.level.isNotEmpty) {
        backBuffer.write('<br>[${_escape(item.level)}]');
      }

      notes.add(
        AnkiNote(
          front: front,
          back: backBuffer.toString(),
          categoryTag: 'Kanji',
          tags: ['Kanji', if (item.level.isNotEmpty) item.level],
        ),
      );
    }

    return notes;
  }

  String _escape(String input) {
    return input.replaceAll('\t', ' ').replaceAll('\n', '<br>');
  }
}
