import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/widgets/difficulty_badge.dart';
import 'package:lyrics_anki_app/core/widgets/jlpt_distribution_bar.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/musical_note_loading.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class LyricsHeader extends ConsumerWidget {
  const LyricsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(lyricsProvider).asData?.value;
    if (analysis == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: AppColors.sakura,
                onPressed: () => context.pop(),
              ),
              if (analysis.youtubeId != null)
                _YouTubeButton(youtubeId: analysis.youtubeId!),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              analysis.song,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: 'Outfit',
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            analysis.artist,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.sakura,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (!analysis.isComplete) ...[
            const SizedBox(height: 12),
            MusicalNoteLoading(
              compact: true,
              message: context.l10n.analysisInProgress,
            ),
          ],
          if (analysis.isComplete) ...[
            const SizedBox(height: 10),
            _DifficultySection(analysis: analysis),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _DifficultySection extends StatelessWidget {
  const _DifficultySection({required this.analysis});

  final AnalysisResult analysis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dist = SongDifficulty.jlptDistributionOf(
      analysis.vocabs,
      analysis.kanji,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              DifficultyBadge(difficulty: analysis.difficulty),
              const Spacer(),
              Text(
                '${analysis.vocabs.length} voc · '
                '${analysis.grammar.length} gram · '
                '${analysis.kanji.length} kan',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          JlptDistributionBar(distribution: dist),
          const SizedBox(height: 8),
          JlptDistributionLegend(distribution: dist, showPercentage: true),
        ],
      ),
    );
  }
}

class _YouTubeButton extends StatelessWidget {
  const _YouTubeButton({required this.youtubeId});

  static final RegExp _youtubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  final String youtubeId;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () async {
        if (!_youtubeIdPattern.hasMatch(youtubeId)) return;
        final url = Uri.https(
          'www.youtube.com',
          '/watch',
          {'v': youtubeId},
        );
        if (await canLaunchUrl(url)) {
          await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
          );
        }
      },
      icon: const Icon(Icons.smart_display_rounded, size: 18),
      label: const Text('Watch on YouTube'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.sakura,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.sakura),
        ),
      ),
    );
  }
}
