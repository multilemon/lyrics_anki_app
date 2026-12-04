import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/widgets/jlpt_distribution_bar.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_stats.dart';
import 'package:lyrics_anki_app/features/srs/presentation/providers/srs_review_notifier.dart';

class SrsDashboard extends ConsumerWidget {
  const SrsDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(srsStatsProvider);
    final theme = Theme.of(context);

    final dueCount = stats.due;
    final totalCount = stats.total;
    final newCount = stats.newCards;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.surface.withValues(alpha: 0.6),
        border: Border.all(
          color: AppColors.sakura.withValues(alpha: 0.1),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: AppColors.sakura),
              const SizedBox(width: 12),
              Text(
                'Vocabulary Mastery',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (dueCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$dueCount due',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SrsStatItem(label: 'Total', value: totalCount.toString()),
              _SrsStatItem(
                label: 'New',
                value: newCount.toString(),
                color: AppColors.matcha,
              ),
              _SrsStatItem(
                label: 'Due',
                value: dueCount.toString(),
                color: dueCount > 0 ? AppColors.error : AppColors.textTertiary,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: dueCount > 0
                  ? () => context.pushNamed('review')
                  : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                dueCount > 0 ? 'Start Review' : 'Nothing to review yet',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sakura,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.surfaceLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (totalCount > 0) ...[
            const SizedBox(height: 24),
            Divider(color: AppColors.sakura.withValues(alpha: 0.1)),
            const SizedBox(height: 16),
            _LearningProgressSection(stats: stats),
          ],
        ],
      ),
    );
  }
}

class _SrsStatItem extends StatelessWidget {
  const _SrsStatItem({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _LearningProgressSection extends StatelessWidget {
  const _LearningProgressSection({required this.stats});

  final SrsStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.trending_up_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              'Learning Progress',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '${stats.total} words learned from ${stats.songs} songs',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        JlptDistributionBar(distribution: stats.jlpt, height: 12),
        const SizedBox(height: 8),
        JlptDistributionLegend(distribution: stats.jlpt),
      ],
    );
  }
}
