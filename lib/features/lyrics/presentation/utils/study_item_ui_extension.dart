import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/study_item.dart';

extension StudyItemUiX on StudyItem {
  Color get accentColor => switch (this) {
    VocabStudyItem() => AppColors.sakura,
    GrammarStudyItem() => AppColors.accent,
    KanjiStudyItem() => AppColors.peach,
  };
}
