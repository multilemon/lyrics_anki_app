import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/services/tts_service.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/study_item.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/utils/study_item_ui_extension.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/result_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';

class InteractiveLookupSheet extends ConsumerStatefulWidget {
  const InteractiveLookupSheet({
    required this.item,
    required this.analysis,
    super.key,
  });

  final StudyItem item;
  final AnalysisResult analysis;

  @override
  ConsumerState<InteractiveLookupSheet> createState() =>
      _InteractiveLookupSheetState();
}

class _InteractiveLookupSheetState
    extends ConsumerState<InteractiveLookupSheet> {
  bool _isInStudyList = false;

  String get _word => widget.item.word;

  @override
  void initState() {
    super.initState();
    _checkStudyList();
  }

  void _checkStudyList() {
    try {
      final repo = ref.read(srsRepositoryProvider);
      _isInStudyList = repo.getAllCards().any((card) => card.word == _word);
    } on Object catch (_) {
      _isInStudyList = false;
    }
  }

  Future<void> _toggleStudyList() async {
    try {
      final repo = ref.read(srsRepositoryProvider);
      if (_isInStudyList) {
        await repo.deleteCard(_word);
        setState(() => _isInStudyList = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Removed "$_word" from Study List'),
              backgroundColor: AppColors.sakura,
            ),
          );
        }
      } else {
        final card = widget.item.toSrsCard(
          songTitle: widget.analysis.song,
          artist: widget.analysis.artist,
        );
        await repo.saveCard(card);
        setState(() => _isInStudyList = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added "$_word" to Study List!'),
              backgroundColor: AppColors.matcha,
            ),
          );
        }
      }
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update Study List: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final themeColor = item.accentColor;
    final jlptLevel = item.jlptLevel;

    final detailsWidget = switch (item) {
      VocabStudyItem(:final vocab) => _VocabLookupDetails(
        vocab: vocab,
        accentColor: themeColor,
      ),
      GrammarStudyItem(:final grammar) => _GrammarLookupDetails(
        grammar: grammar,
      ),
      KanjiStudyItem(:final kanji) => _KanjiLookupDetails(kanji: kanji),
    };

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.82),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.4),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: themeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: themeColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              item.typeLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: themeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (jlptLevel.trim().isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Tag(
                              label: jlptLevel,
                              color: themeColor,
                            ),
                          ],
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.textSecondary,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _word,
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Serif',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.volume_up_rounded),
                        onPressed: () =>
                            ref.read(ttsServiceProvider).speak(_word),
                        style: IconButton.styleFrom(
                          foregroundColor: themeColor,
                          backgroundColor: themeColor.withValues(alpha: 0.1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        icon: Icon(
                          _isInStudyList
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                        ),
                        onPressed: _toggleStudyList,
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: _isInStudyList
                              ? AppColors.matcha
                              : AppColors.sakura,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  detailsWidget,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VocabLookupDetails extends StatelessWidget {
  const _VocabLookupDetails({
    required this.vocab,
    required this.accentColor,
  });

  final Vocab vocab;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              vocab.reading,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
                fontFamily: 'Serif',
              ),
            ),
            if (vocab.partOfSpeech.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                '[${vocab.partOfSpeech}]',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Text(
          vocab.meaning,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
        if (vocab.context.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Song Context:',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              vocab.context,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
        if (vocab.nuanceNote.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Nuance Note:',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            vocab.nuanceNote,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _GrammarLookupDetails extends StatelessWidget {
  const _GrammarLookupDetails({required this.grammar});

  final Grammar grammar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Usage: ${grammar.usage}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          grammar.explanation,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _KanjiLookupDetails extends StatelessWidget {
  const _KanjiLookupDetails({required this.kanji});

  final Kanji kanji;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Readings:',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                kanji.readings,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontFamily: 'Serif',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Meanings:',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textTertiary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          kanji.meanings,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
