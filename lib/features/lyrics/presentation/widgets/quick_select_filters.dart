import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class QuickSelectFilters extends ConsumerWidget {
  const QuickSelectFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(lyricsProvider).asData?.value;
    if (analysis == null || !analysis.isComplete) {
      return const SizedBox.shrink();
    }

    final selected = ref.watch(selectionManagerProvider);
    final notifier = ref.read(selectionManagerProvider.notifier);

    final orderedLevels = kJlptLevels.reversed.toList(growable: false);
    final presentLevels = <String>{};
    var hasOther = false;

    void recordLevel(String? normalized) {
      if (normalized != null) {
        presentLevels.add(normalized);
      } else {
        hasOther = true;
      }
    }

    for (final v in analysis.vocabs) {
      recordLevel(effectiveVocabJlpt(v.jlptV, v.jlptK));
    }
    for (final g in analysis.grammar) {
      recordLevel(normalizeJlptLevel(g.level));
    }
    for (final k in analysis.kanji) {
      recordLevel(normalizeJlptLevel(k.level));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          FilterChip(
            label: context.l10n.allFilter,
            value: selected.isAllSelected(analysis),
            onChanged: (val) => notifier.toggleAll(analysis, select: val),
          ),
          const SizedBox(width: 8),
          for (final level in orderedLevels)
            if (presentLevels.contains(level)) ...[
              FilterChip(
                label: level,
                value: selected.isLevelSelected(analysis, level),
                onChanged: (val) =>
                    notifier.toggleLevel(analysis, level, select: val),
              ),
              const SizedBox(width: 8),
            ],
          if (hasOther)
            FilterChip(
              label: context.l10n.otherFilter,
              value: selected.isOtherSelected(analysis),
              onChanged: (val) => notifier.toggleOther(analysis, select: val),
            ),
        ],
      ),
    );
  }
}

class FilterChip extends StatelessWidget {
  const FilterChip({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
      selectedColor: AppColors.sakura,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: value ? AppColors.background : AppColors.textSecondary,
        fontWeight: value ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: value ? AppColors.sakura : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
