import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/filtered_study_list.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/jlpt_tag.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/result_card.dart';

class KanjiList extends StatelessWidget {
  const KanjiList({
    required this.kanjiList,
    required this.isLoading,
    super.key,
  });

  final List<Kanji> kanjiList;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilteredStudyList<Kanji>(
      items: kanjiList,
      isLoading: isLoading,
      emptyText: 'No kanji found.',
      levelExtractor: (k) => k.level,
      itemBuilder: (context, kanji, index) => KanjiItem(
        index: index,
        kanji: kanji,
      ),
    );
  }
}

class KanjiItem extends ConsumerWidget {
  const KanjiItem({required this.index, required this.kanji, super.key});

  final int index;
  final Kanji kanji;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isSelected = ref.watch(
      selectionManagerProvider.select((s) => s.kanjiIndices.contains(index)),
    );

    return ResultCard(
      leadingContent: CircleAvatar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.textPrimary,
        child: Text(kanji.char, style: const TextStyle(fontSize: 20)),
      ),
      title: Text(
        kanji.meanings,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        kanji.readings
            .split('|')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .join(' ｜ '),
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textTertiary,
        ),
      ),
      trailingTag: JlptTag(level: kanji.level, color: AppColors.sakura),
      isSelected: isSelected,
      onToggle: () {
        ref
            .read(selectionManagerProvider.notifier)
            .toggle(SelectionType.kanji, index);
      },
      themeColor: AppColors.sakura,
    );
  }
}
