import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/study_item.dart';

class LyricMatch {
  const LyricMatch({
    required this.start,
    required this.end,
    required this.item,
  });

  final int start;
  final int end;
  final StudyItem item;
}

class LyricsMatchEngine {
  const LyricsMatchEngine();

  static final _timestampPattern = RegExp(r'\[\d{2}:\d{2}\.\d{2,3}\]');
  static final _grammarPrefixPattern = RegExp(r'^[A-Za-z]+\.');

  String cleanLyrics(String rawLyrics) {
    return rawLyrics.replaceAll(_timestampPattern, '');
  }

  List<LyricMatch> findMatches({
    required String cleanedLyrics,
    required AnalysisResult analysis,
    required String userJlptLevel,
  }) {
    if (cleanedLyrics.isEmpty) return const [];

    final matches = <LyricMatch>[];

    void addItemMatches(StudyItem item, {bool allowGrammarClean = false}) {
      var text = item.word.trim();
      if (allowGrammarClean && !cleanedLyrics.contains(text)) {
        text = _cleanGrammarText(text);
      }
      if (text.isEmpty) return;

      var start = 0;
      while (true) {
        final idx = cleanedLyrics.indexOf(text, start);
        if (idx == -1) break;
        matches.add(LyricMatch(start: idx, end: idx + text.length, item: item));
        start = idx + 1;
      }
    }

    for (final v in analysis.vocabs) {
      if (shouldShowJlpt(v.jlptV, userJlptLevel)) {
        addItemMatches(VocabStudyItem(v));
      }
    }
    for (final g in analysis.grammar) {
      if (shouldShowJlpt(g.level, userJlptLevel)) {
        addItemMatches(GrammarStudyItem(g), allowGrammarClean: true);
      }
    }
    for (final k in analysis.kanji) {
      if (shouldShowJlpt(k.level, userJlptLevel)) {
        addItemMatches(KanjiStudyItem(k));
      }
    }

    // Sort by earliest start, then longest match first.
    matches.sort((a, b) {
      if (a.start != b.start) return a.start.compareTo(b.start);
      return b.end.compareTo(a.end);
    });

    final nonOverlapping = <LyricMatch>[];
    var lastEnd = 0;
    for (final m in matches) {
      if (m.start >= lastEnd) {
        nonOverlapping.add(m);
        lastEnd = m.end;
      }
    }

    return nonOverlapping;
  }

  String _cleanGrammarText(String input) {
    return input
        .replaceAll(_grammarPrefixPattern, '')
        .replaceAll('~', '')
        .replaceAll('～', '')
        .trim();
  }
}
