import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';

extension VocabSrsMapper on Vocab {
  SrsCard toSrsCard({
    required String songTitle,
    required String artist,
  }) {
    return SrsCard.newCard(
      word: word,
      reading: reading,
      meaning: meaning,
      songTitle: songTitle,
      artist: artist,
      jlptV: jlptV,
      context: context,
    );
  }
}

extension GrammarSrsMapper on Grammar {
  SrsCard toSrsCard({
    required String songTitle,
    required String artist,
  }) {
    return SrsCard.newCard(
      word: point,
      reading: usage,
      meaning: explanation,
      songTitle: songTitle,
      artist: artist,
    );
  }
}

extension KanjiSrsMapper on Kanji {
  SrsCard toSrsCard({
    required String songTitle,
    required String artist,
  }) {
    return SrsCard.newCard(
      word: char,
      reading: readings,
      meaning: meanings,
      songTitle: songTitle,
      artist: artist,
    );
  }
}
