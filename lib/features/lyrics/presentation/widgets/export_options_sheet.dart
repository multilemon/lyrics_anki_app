import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/export_dialogs.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/widgets/renshuu_export_dialog.dart';
import 'package:lyrics_anki_app/features/srs/domain/mappers/study_item_srs_mapper.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

void showExportOptionsSheet({
  required BuildContext context,
  required WidgetRef ref,
}) {
  final analysis = ref.read(lyricsProvider).asData?.value;
  if (analysis == null) return;

  final selectedState = ref.read(selectionManagerProvider);

  final selectedVocabs = [
    for (final i in selectedState.vocabIndices)
      if (i < analysis.vocabs.length) analysis.vocabs[i],
  ];
  final selectedGrammar = [
    for (final i in selectedState.grammarIndices)
      if (i < analysis.grammar.length) analysis.grammar[i],
  ];
  final selectedKanji = [
    for (final i in selectedState.kanjiIndices)
      if (i < analysis.kanji.length) analysis.kanji[i],
  ];

  final plainTextVocabs = selectedVocabs
      .map((v) => v.word)
      .where((w) => w.isNotEmpty)
      .toList();
  final plainTextGrammar = selectedGrammar
      .map((g) => g.point)
      .where((p) => p.isNotEmpty)
      .toList();
  final plainTextKanji = selectedKanji
      .map((k) => k.char)
      .where((c) => c.isNotEmpty && !plainTextVocabs.contains(c))
      .toList();

  if (selectedVocabs.isEmpty &&
      selectedGrammar.isEmpty &&
      selectedKanji.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select items to export')),
    );
    return;
  }

  final l10n = context.l10n;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.exportOptions,
              style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _ExportOptionTile(
              icon: Icons.psychology_rounded,
              accentColor: AppColors.matcha,
              title: 'Add to Study List',
              subtitle: 'Save to in-app Spaced Repetition System',
              onTap: () async {
                Navigator.pop(sheetContext);
                final count = await _saveToStudyList(
                  ref: ref,
                  analysis: analysis,
                  vocabs: selectedVocabs,
                  grammar: selectedGrammar,
                  kanji: selectedKanji,
                );
                if (context.mounted) {
                  ref.read(selectionManagerProvider.notifier).clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added $count items to your study list!'),
                      backgroundColor: AppColors.matcha,
                    ),
                  );
                }
              },
            ),
            const Divider(indent: 72, endIndent: 16, height: 1),
            _ExportOptionTile(
              icon: Icons.style_rounded,
              accentColor: AppColors.sakura,
              title: l10n.exportAnkiOption,
              subtitle: l10n.exportAnkiDescription,
              onTap: () {
                Navigator.pop(sheetContext);
                showAnkiExportDialog(
                  context: context,
                  ref: ref,
                  analysis: analysis,
                  selectedVocabs: selectedVocabs,
                  selectedGrammar: selectedGrammar,
                  selectedKanji: selectedKanji,
                );
              },
            ),
            const Divider(indent: 72, endIndent: 16, height: 1),
            _ExportOptionTile(
              icon: Icons.sync_rounded,
              accentColor: AppColors.peach,
              badgeAlpha: 0.14,
              title: 'Export to Renshuu',
              subtitle: 'Send selected Vocab, Kanji & Grammar to Renshuu',
              onTap: () {
                Navigator.pop(sheetContext);
                showRenshuuExportFlow(
                  context: context,
                  ref: ref,
                  analysis: analysis,
                  selectedVocabs: selectedVocabs,
                  selectedKanji: selectedKanji,
                  selectedGrammar: selectedGrammar,
                );
              },
            ),
            const Divider(indent: 72, endIndent: 16, height: 1),
            _ExportOptionTile(
              icon: Icons.text_snippet_rounded,
              accentColor: AppColors.sakura,
              title: l10n.exportPlainTextOption,
              subtitle: l10n.exportPlainTextDescription,
              onTap: () {
                Navigator.pop(sheetContext);
                showDialog<void>(
                  context: context,
                  builder: (ctx) => PlainTextExportDialog(
                    vocabs: plainTextVocabs,
                    grammar: plainTextGrammar,
                    kanji: plainTextKanji,
                    songTitle: analysis.song,
                    artist: analysis.artist,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

Future<int> _saveToStudyList({
  required WidgetRef ref,
  required AnalysisResult analysis,
  required List<Vocab> vocabs,
  required List<Grammar> grammar,
  required List<Kanji> kanji,
}) async {
  final repo = ref.read(srsRepositoryProvider);
  final cards = [
    for (final v in vocabs)
      v.toSrsCard(songTitle: analysis.song, artist: analysis.artist),
    for (final g in grammar)
      g.toSrsCard(songTitle: analysis.song, artist: analysis.artist),
    for (final k in kanji)
      k.toSrsCard(songTitle: analysis.song, artist: analysis.artist),
  ];
  for (final card in cards) {
    await repo.saveCard(card);
  }
  return cards.length;
}

class _ExportOptionTile extends StatelessWidget {
  const _ExportOptionTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeAlpha = 0.1,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final double badgeAlpha;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: badgeAlpha),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: accentColor),
      ),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textTertiary,
          fontSize: 12,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textTertiary,
      ),
      onTap: onTap,
    );
  }
}
