import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';

class AnalysisResponseParser {
  const AnalysisResponseParser();

  Future<AnalysisResult> parse(String jsonString) {
    return compute(_parseIsolate, jsonString);
  }

  List<Vocab> repairVocabList(List<Vocab> vocabs) {
    return vocabs.map(repairSingleVocab).toList();
  }

  static Vocab repairSingleVocab(Vocab v) {
    final normalizedV = normalizeJlptLevel(v.jlptV);
    final normalizedK = normalizeJlptLevel(v.jlptK);
    if (normalizedV == null && normalizedK != null) {
      final contextIsJlpt = normalizeJlptLevel(v.context) != null;
      return Vocab(
        word: v.word,
        reading: v.reading,
        meaning: v.meaning,
        partOfSpeech: v.partOfSpeech.isNotEmpty ? v.partOfSpeech : v.jlptV,
        jlptV: normalizedK,
        jlptK: contextIsJlpt
            ? (normalizeJlptLevel(v.context) ?? v.context)
            : '',
        context: contextIsJlpt ? '' : v.context,
        nuanceNote: v.nuanceNote,
      );
    }
    return v;
  }

  String extractJson(String text) {
    final source = text.trim();
    final startIndex = source.indexOf('{');
    if (startIndex == -1) return source;

    var braceCount = 0;
    var endIndex = -1;
    var inString = false;
    var escaped = false;

    for (var i = startIndex; i < source.length; i++) {
      final char = source[i];

      if (escaped) {
        escaped = false;
        continue;
      }
      if (char == r'\') {
        escaped = true;
        continue;
      }
      if (char == '"') {
        inString = !inString;
        continue;
      }
      if (inString) continue;

      if (char == '{') {
        braceCount++;
      } else if (char == '}') {
        braceCount--;
        if (braceCount == 0) {
          endIndex = i;
          break;
        }
      }
    }

    if (endIndex != -1) {
      return source.substring(startIndex, endIndex + 1);
    }

    final lastIndex = source.lastIndexOf('}');
    if (lastIndex > startIndex) {
      return source.substring(startIndex, lastIndex + 1);
    }

    return source;
  }

  static AnalysisResult _parseIsolate(String jsonString) {
    try {
      final parsed = jsonDecode(jsonString);
      if (parsed is! Map<String, dynamic>) {
        return AnalysisResult(vocabs: [], grammar: [], kanji: []);
      }

      final vocabs = _parseList(parsed, 'vocab', _mapToVocab);
      final grammar = _parseList(parsed, 'grammar', _mapToGrammar);
      final kanji = _parseList(parsed, 'kanji', _mapToKanji);
      final verses = _parseList(parsed, 'verses', _mapToLyricVerse);

      var songTitle = '';
      var artistName = '';
      final songData = parsed['song'];
      if (songData is Map<String, dynamic>) {
        songTitle = songData['title']?.toString() ?? '';
        artistName = songData['artist']?.toString() ?? '';
      }

      return AnalysisResult(
        vocabs: vocabs,
        grammar: grammar,
        kanji: kanji,
        song: songTitle,
        artist: artistName,
        lyrics: parsed['lyrics']?.toString() ?? '',
        verses: verses,
      );
    } on Exception catch (_) {
      throw const FormatException(
        'Failed to parse AI response: Invalid JSON format.',
      );
    }
  }

  static List<T> _parseList<T>(
    Map<String, dynamic> parsed,
    String key,
    T Function(dynamic) mapper,
  ) {
    final raw = parsed[key];
    if (raw is List<dynamic>) {
      return raw.map(mapper).toList();
    }
    return <T>[];
  }

  static Vocab _emptyVocab() => Vocab(
    word: '',
    reading: '',
    partOfSpeech: '',
    meaning: '',
    jlptV: '',
    jlptK: '',
    context: '',
    nuanceNote: '',
  );

  static Grammar _emptyGrammar() =>
      Grammar(point: '', level: '', explanation: '', usage: '');

  static Kanji _emptyKanji() =>
      Kanji(char: '', level: '', meanings: '', readings: '');

  static Vocab _mapToVocab(dynamic data) {
    if (data is List<dynamic>) {
      if (data.isEmpty) return _emptyVocab();

      final col3 = _safeString(data, 3);
      final col4 = _safeString(data, 4);
      final col5 = _safeString(data, 5);
      final col6 = _safeString(data, 6);
      final col7 = _safeString(data, 7);

      if (normalizeJlptLevel(col3) == null &&
          normalizeJlptLevel(col4) != null) {
        final col5IsJlpt = normalizeJlptLevel(col5) != null;
        return Vocab(
          word: _safeString(data, 0),
          reading: _safeString(data, 1),
          meaning: _safeString(data, 2),
          partOfSpeech: col3,
          jlptV: normalizeJlptLevel(col4) ?? col4,
          jlptK: col5IsJlpt ? (normalizeJlptLevel(col5) ?? col5) : '',
          context: col5IsJlpt ? (col7.isNotEmpty ? col6 : '') : col5,
          nuanceNote: col7.isNotEmpty ? col7 : col6,
        );
      }

      return Vocab(
        word: _safeString(data, 0),
        reading: _safeString(data, 1),
        partOfSpeech: '',
        meaning: _safeString(data, 2),
        jlptV: normalizeJlptLevel(col3) ?? col3,
        jlptK: normalizeJlptLevel(col4) ?? col4,
        context: col5,
        nuanceNote: col6,
      );
    } else if (data is Map<String, dynamic>) {
      return Vocab(
        word: data['word']?.toString() ?? '',
        reading: data['reading']?.toString() ?? '',
        partOfSpeech: data['partOfSpeech']?.toString() ?? '',
        meaning: data['meaning']?.toString() ?? '',
        jlptV: data['jlpt_v']?.toString() ?? '',
        jlptK: data['jlpt_k']?.toString() ?? '',
        context: data['context']?.toString() ?? '',
        nuanceNote: data['nuance_note']?.toString() ?? '',
      );
    }
    return _emptyVocab();
  }

  static Grammar _mapToGrammar(dynamic data) {
    if (data is List<dynamic>) {
      if (data.isEmpty) return _emptyGrammar();
      return Grammar(
        point: _safeString(data, 0),
        level: _safeString(data, 1),
        explanation: _safeString(data, 2),
        usage: _safeString(data, 3),
      );
    } else if (data is Map<String, dynamic>) {
      return Grammar(
        point: data['point']?.toString() ?? '',
        level: data['level']?.toString() ?? '',
        explanation: data['explanation']?.toString() ?? '',
        usage: data['usage']?.toString() ?? '',
      );
    }
    return _emptyGrammar();
  }

  static Kanji _mapToKanji(dynamic data) {
    if (data is List<dynamic>) {
      if (data.isEmpty) return _emptyKanji();
      return Kanji(
        char: _safeString(data, 0),
        level: _safeString(data, 1),
        meanings: _safeString(data, 2),
        readings: _safeString(data, 3),
      );
    } else if (data is Map<String, dynamic>) {
      return Kanji(
        char: data['char']?.toString() ?? '',
        level: data['level']?.toString() ?? '',
        meanings: data['meanings']?.toString() ?? '',
        readings: data['readings']?.toString() ?? '',
      );
    }
    return _emptyKanji();
  }

  static LyricVerse _mapToLyricVerse(dynamic data) {
    if (data is List<dynamic>) {
      return LyricVerse(
        original: _safeString(data, 0),
        translation: _safeString(data, 1),
        nuance: _safeString(data, 2),
      );
    } else if (data is Map<String, dynamic>) {
      return LyricVerse(
        original: data['original']?.toString() ?? '',
        translation: data['translation']?.toString() ?? '',
        nuance: data['nuance']?.toString() ?? '',
      );
    }
    return LyricVerse(original: '', translation: '', nuance: '');
  }

  static String _safeString(List<dynamic> list, int index) {
    if (index < 0 || index >= list.length) return '';
    return list[index]?.toString() ?? '';
  }
}
