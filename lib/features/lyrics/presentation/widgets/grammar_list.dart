import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/filtered_study_list.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/jlpt_tag.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/result_card.dart';

class GrammarList extends StatelessWidget {
  const GrammarList({
    required this.grammarList,
    required this.isLoading,
    super.key,
  });

  final List<Grammar> grammarList;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilteredStudyList<Grammar>(
      items: grammarList,
      isLoading: isLoading,
      emptyText: 'No grammar points found.',
      levelExtractor: (g) => g.level,
      itemBuilder: (context, grammar, index) => GrammarItem(
        index: index,
        grammar: grammar,
      ),
    );
  }
}

class GrammarItem extends ConsumerWidget {
  const GrammarItem({required this.index, required this.grammar, super.key});

  final int index;
  final Grammar grammar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isSelected = ref.watch(
      selectionManagerProvider.select((s) => s.grammarIndices.contains(index)),
    );

    return ResultCard(
      title: Text(
        grammar.point,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            grammar.explanation,
            style: theme.textTheme.bodyMedium,
          ),
          if (grammar.usage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Usage: ${grammar.usage}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
        ],
      ),
      trailingTag: JlptTag(level: grammar.level, color: AppColors.sakura),
      isSelected: isSelected,
      onToggle: () {
        ref
            .read(selectionManagerProvider.notifier)
            .toggle(SelectionType.grammar, index);
      },
      themeColor: AppColors.sakura,
    );
  }
}
