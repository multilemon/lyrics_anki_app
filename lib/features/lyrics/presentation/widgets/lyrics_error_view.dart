import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/home/presentation/providers/home_form_signal_provider.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/paste_lyrics_provider.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/target_language_notifier.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class LyricsErrorView extends ConsumerWidget {
  const LyricsErrorView({
    required this.error,
    super.key,
  });

  final Object error;

  static const String genericReleaseErrorMessage =
      'Something went wrong while analyzing this song.\n'
      'Please try again.';

  /// Resolves a safe user-facing error body without leaking internal SDK
  /// exception messages in release builds.
  static String resolveDisplayMessage(
    Object error, {
    bool isRelease = kReleaseMode,
  }) {
    if (error is NotJapaneseLyricsException) {
      return 'This song does not appear to be primarily in Japanese.';
    }
    if (error is LyricsUnavailableException) {
      return 'Could not find lyrics for this song.\n'
          'You can paste your own lyrics instead!';
    }
    if (error is FormatException) {
      return 'Sometimes AI makes a mistake.\n'
          'Please try again.';
    }

    final errorMsg = error.toString();
    if (errorMsg.contains('not appear to be primarily in Japanese')) {
      return 'This song does not appear to be primarily in Japanese.';
    }
    if (errorMsg.contains('LYRICS_NOT_FOUND')) {
      return 'Could not find lyrics for this song.\n'
          'You can paste your own lyrics instead!';
    }
    if (errorMsg.contains('JSON Parse Error') ||
        errorMsg.contains('FormatException')) {
      return 'Sometimes AI makes a mistake.\n'
          'Please try again.';
    }

    if (isRelease) {
      return genericReleaseErrorMessage;
    }
    return errorMsg.replaceAll('Exception: ', '');
  }

  void _goBack(BuildContext context, WidgetRef ref, {bool clearForm = false}) {
    if (clearForm) {
      ref.read(clearHomeFormSignalProvider.notifier).increment();
    }
    ref.invalidate(lyricsProvider);
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final e = error;

    if (e is SongNotFoundException) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              const Icon(
                Icons.search_off_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.songNotFound,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.songNotFoundMessage(
                  e.title,
                  e.artist,
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _goBack(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sakura,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Search'),
              ),
              const SizedBox(height: 32),

              // ─── Song Suggestions ───
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Try these popular songs instead:',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._kSongSuggestions.map(
                      (s) => _SuggestionChip(
                        title: s.title,
                        artist: s.artist,
                        onTap: () {
                          ref
                              .read(
                                clearHomeFormSignalProvider.notifier,
                              )
                              .increment();
                          ref.read(selectionManagerProvider.notifier).clear();
                          final targetLanguage = ref.read(
                            targetLanguageProvider,
                          );
                          unawaited(
                            ref
                                .read(lyricsProvider.notifier)
                                .analyzeSong(
                                  s.title,
                                  s.artist,
                                  targetLanguage,
                                ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      );
    }

    if (e is ServerOverloadedException) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: AppColors.sakura,
              ),
              const SizedBox(height: 16),
              Text(
                'AI is Busy',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The AI service is currently overloaded (503).\n'
                'This happens with the Free Tier.\n'
                'Please wait a moment and try again.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _goBack(context, ref),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sakura,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(lyricsProvider.notifier).retry();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sakura,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (e is QuotaExceededException) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_empty_rounded,
                size: 48,
                color: AppColors.sakura,
              ),
              const SizedBox(height: 16),
              Text(
                'Daily Limit Reached',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "You've hit the daily usage limit for the free AI tier.\n"
                'Please try again tomorrow.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => _goBack(context, ref),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sakura,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // General Error Handling
    final errorMsg = e.toString();
    final isNotJapanese =
        e is NotJapaneseLyricsException ||
        errorMsg.contains('not appear to be primarily in Japanese');
    final isLyricsNotFound =
        e is LyricsUnavailableException ||
        errorMsg.contains('LYRICS_NOT_FOUND');
    final displayMessage = resolveDisplayMessage(e);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 48),
            Icon(
              isNotJapanese
                  ? Icons.translate_rounded
                  : isLyricsNotFound
                  ? Icons.library_music_rounded
                  : Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              isNotJapanese
                  ? 'Language Mismatch'
                  : isLyricsNotFound
                  ? 'Lyrics Unavailable'
                  : 'Analysis Failed',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              displayMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 32),
            // ─── Lyrics Not Found: Paste shortcut ───
            if (isLyricsNotFound) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  _goBack(context, ref);
                  // Signal home to show paste field
                  ref
                      .read(
                        showPasteLyricsProvider.notifier,
                      )
                      .show();
                },
                icon: const Icon(Icons.content_paste_rounded),
                label: const Text('Paste Your Own Lyrics'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.sakura,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (isNotJapanese || isLyricsNotFound)
              ElevatedButton.icon(
                onPressed: () => _goBack(context, ref),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Search'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sakura,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _goBack(context, ref),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sakura,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(lyricsProvider.notifier).retry();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry Analysis'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sakura,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
//  Song Suggestions for Error Recovery
// ─────────────────────────────────────────────────────

class _SongSuggestionData {
  const _SongSuggestionData({
    required this.title,
    required this.artist,
  });

  final String title;
  final String artist;
}

const _kSongSuggestions = [
  _SongSuggestionData(
    title: 'Lemon',
    artist: '米津玄師',
  ),
  _SongSuggestionData(
    title: '夜に駆ける',
    artist: 'YOASOBI',
  ),
  _SongSuggestionData(
    title: 'Pretender',
    artist: 'Official髭男dism',
  ),
];

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.title,
    required this.artist,
    required this.onTap,
  });

  final String title;
  final String artist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.music_note_rounded,
                  size: 16,
                  color: AppColors.sakura,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: ' — $artist',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
