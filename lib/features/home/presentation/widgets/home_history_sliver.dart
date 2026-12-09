import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/widgets/difficulty_badge.dart';
import 'package:lyrics_anki_app/features/home/presentation/providers/history_notifier.dart';
import 'package:lyrics_anki_app/features/home/presentation/widgets/song_suggestion_card.dart';
import 'package:lyrics_anki_app/features/home/presentation/widgets/storage_warning_banner.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';
import 'package:shimmer/shimmer.dart';

class HomeHistorySliver extends ConsumerWidget {
  const HomeHistorySliver({
    required this.onSuggestionTap,
    required this.onHistoryItemTap,
    super.key,
  });

  final void Function(String title, String artist) onSuggestionTap;
  final ValueChanged<HistoryItem> onHistoryItemTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final historyAsync = ref.watch(historyProvider);

    return historyAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: SongSuggestionCard(
              onSuggestionTap: onSuggestionTap,
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Text(
                      l10n.recentAnalysisTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: 'Serif',
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Consumer(
                builder: (context, ref, _) {
                  final repo = ref.watch(historyRepositoryProvider);
                  if (!repo.isReady) {
                    return const StorageWarningBanner();
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = items[index];
                  final artist = item.artist.isNotEmpty
                      ? item.artist
                      : l10n.unknownArtist;
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 350 + index * 90),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(22 * (1 - value), 0),
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.sakura.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            hoverColor: AppColors.sakura.withValues(alpha: 0.1),
                            splashColor: AppColors.sakura.withValues(
                              alpha: 0.15,
                            ),
                            title: Text(
                              item.songTitle,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '$artist · ${item.targetLanguage}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.sakura,
                                  ),
                                ),
                                if (item.vocabs.isNotEmpty ||
                                    item.kanji.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  DifficultyBadge(
                                    difficulty: item.difficulty,
                                    compact: true,
                                  ),
                                ],
                              ],
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: AppColors.sakura,
                            ),
                            onTap: () => onHistoryItemTap(item),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                childCount: items.length,
              ),
            ),
          ],
        );
      },
      loading: () => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Shimmer.fromColors(
            baseColor: AppColors.surfaceLight,
            highlightColor: AppColors.surface,
            child: Column(
              children: List.generate(
                3,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      error: (_, _) => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('Unable to load recent analysis history.'),
        ),
      ),
    );
  }
}
