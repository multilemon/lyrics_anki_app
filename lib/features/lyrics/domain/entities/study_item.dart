import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/mappers/study_item_srs_mapper.dart';

sealed class StudyItem {
  const StudyItem();

  String get word;
  String get jlptLevel;
  String get typeKey;
  String get typeLabel;
  Color get accentColor;

  SrsCard toSrsCard({
    required String songTitle,
    required String artist,
  });
}

final class VocabStudyItem extends StudyItem {
  const VocabStudyItem(this.vocab);

  final Vocab vocab;

  @override
  String get word => vocab.word;

  @override
  String get jlptLevel => vocab.jlptV;

  @override
  String get typeKey => 'vocab';

  @override
  String get typeLabel => 'Vocabulary';

  @override
  Color get accentColor => AppColors.sakura;

  @override
  SrsCard toSrsCard({required String songTitle, required String artist}) =>
      vocab.toSrsCard(songTitle: songTitle, artist: artist);
}

final class GrammarStudyItem extends StudyItem {
  const GrammarStudyItem(this.grammar);

  final Grammar grammar;

  @override
  String get word => grammar.point;

  @override
  String get jlptLevel => grammar.level;

  @override
  String get typeKey => 'grammar';

  @override
  String get typeLabel => 'Grammar';

  @override
  Color get accentColor => AppColors.accent;

  @override
  SrsCard toSrsCard({required String songTitle, required String artist}) =>
      grammar.toSrsCard(songTitle: songTitle, artist: artist);
}

final class KanjiStudyItem extends StudyItem {
  const KanjiStudyItem(this.kanji);

  final Kanji kanji;

  @override
  String get word => kanji.char;

  @override
  String get jlptLevel => kanji.level;

  @override
  String get typeKey => 'kanji';

  @override
  String get typeLabel => 'Kanji';

  @override
  Color get accentColor => AppColors.peach;

  @override
  SrsCard toSrsCard({required String songTitle, required String artist}) =>
      kanji.toSrsCard(songTitle: songTitle, artist: artist);
}
