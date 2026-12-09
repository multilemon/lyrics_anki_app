import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/services/analytics_service.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/services/lyrics_match_engine.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/utils/study_item_ui_extension.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/interactive_lookup_sheet.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/jlpt_level_notifier.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class LyricsView extends ConsumerStatefulWidget {
  const LyricsView({
    required this.analysis,
    this.matchEngine = const LyricsMatchEngine(),
    super.key,
  });

  final AnalysisResult analysis;
  final LyricsMatchEngine matchEngine;

  @override
  ConsumerState<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends ConsumerState<LyricsView> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _showPopup(LyricMatch match) {
    ref
        .read(analyticsServiceProvider)
        .logItemView(
          type: match.item.typeKey,
          item: match.item.word,
          source: 'lyrics_highlight',
        );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => InteractiveLookupSheet(
        item: match.item,
        analysis: widget.analysis,
      ),
    );
  }

  List<TextSpan> _buildSpans(String jlptLevel) {
    _disposeRecognizers();

    final lyrics = widget.matchEngine.cleanLyrics(widget.analysis.lyrics);
    if (lyrics.isEmpty) return const [];

    final validMatches = widget.matchEngine.findMatches(
      cleanedLyrics: lyrics,
      analysis: widget.analysis,
      userJlptLevel: jlptLevel,
    );

    final spans = <TextSpan>[];
    var currentIndex = 0;
    final baseStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      height: 1.8,
      fontSize: 16,
    );

    for (final m in validMatches) {
      if (m.start > currentIndex) {
        spans.add(
          TextSpan(
            text: lyrics.substring(currentIndex, m.start),
            style: baseStyle,
          ),
        );
      }

      final color = m.item.accentColor;
      final recognizer = TapGestureRecognizer()..onTap = () => _showPopup(m);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: lyrics.substring(m.start, m.end),
          style: baseStyle?.copyWith(
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
            decorationColor: color,
            decorationStyle: TextDecorationStyle.solid,
            decorationThickness: 2,
          ),
          recognizer: recognizer,
        ),
      );

      currentIndex = m.end;
    }

    if (currentIndex < lyrics.length) {
      spans.add(
        TextSpan(
          text: lyrics.substring(currentIndex),
          style: baseStyle,
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.analysis.lyrics.isEmpty) {
      return Center(
        child: Text(
          context.l10n.noLyricsAvailable,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    final jlptLevel = ref.watch(jlptLevelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 88,
      ),
      child: SelectableText.rich(
        TextSpan(
          children: _buildSpans(jlptLevel),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
