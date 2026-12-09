import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lyrics_anki_app/core/constants/supported_languages.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/theme/app_text_styles.dart';
import 'package:lyrics_anki_app/core/widgets/animated_reveal_text.dart';
import 'package:lyrics_anki_app/core/widgets/neural_background.dart';
import 'package:lyrics_anki_app/core/widgets/neural_pulse_button.dart';
import 'package:lyrics_anki_app/features/home/presentation/providers/home_form_signal_provider.dart';
import 'package:lyrics_anki_app/features/home/presentation/widgets/home_history_sliver.dart';
import 'package:lyrics_anki_app/features/home/presentation/widgets/language_search_dialog.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/paste_lyrics_provider.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/target_language_notifier.dart';
import 'package:lyrics_anki_app/features/settings/presentation/widgets/settings_bottom_sheet.dart';
import 'package:lyrics_anki_app/features/srs/presentation/widgets/srs_dashboard.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _lyricsController = TextEditingController();
  bool _showLyricsInput = false;

  // ── Neural Expressive UI: staggered entry animations ─────────────────────
  late final AnimationController _entryController;
  late final Animation<double> _section0; // header
  late final Animation<double> _section1; // analyze card
  late final Animation<double> _section2; // SRS dashboard
  late final Animation<double> _section3; // history

  @override
  void initState() {
    super.initState();

    // Single controller drives all four staggered section reveals.
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _section0 = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0, 0.55, curve: Curves.easeOutCubic),
    );
    _section1 = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.18, 0.70, curve: Curves.easeOutCubic),
    );
    _section2 = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic),
    );
    _section3 = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
    );

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _titleController.dispose();
    _artistController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }

  void _handleAnalyze() {
    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();

    if (title.isEmpty || artist.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter both Song Title and Artist Name',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final customLyrics = _lyricsController.text.trim();

    _dispatchAnalysis(
      title,
      artist,
      customLyrics: customLyrics.isNotEmpty ? customLyrics : null,
    );
  }

  void _dispatchAnalysis(
    String title,
    String artist, {
    String? customLyrics,
  }) {
    final targetLanguage = ref.read(targetLanguageProvider);
    ref.read(selectionManagerProvider.notifier).clear();
    unawaited(
      ref
          .read(lyricsProvider.notifier)
          .analyzeSong(
            title,
            artist,
            targetLanguage,
            customLyrics: customLyrics,
          ),
    );
    context.pushNamed('lyrics');
  }

  void _onHistoryItemTap(HistoryItem item) {
    ref.read(selectionManagerProvider.notifier).clear();
    ref.read(lyricsProvider.notifier).loadFromHistory(item);
    context.pushNamed('lyrics');
  }

  void _handleSuggestionTap(String title, String artist) {
    _titleController.text = title;
    _artistController.text = artist;
    _dispatchAnalysis(title, artist);
  }

  // ─── Section reveal helper ──────────────────────────────────────────────────
  /// Wraps [child] in a fade + upward slide driven by [animation].
  Widget _buildSectionReveal({
    required Animation<double> animation,
    required Widget child,
  }) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for clear signal
    ref.listen(clearHomeFormSignalProvider, (_, _) {
      _titleController.clear();
      _artistController.clear();
      _lyricsController.clear();
      setState(() => _showLyricsInput = false);
    });

    // Listen for "paste lyrics" signal from error view
    ref.listen<bool>(showPasteLyricsProvider, (prev, next) {
      if (next && prev != true) {
        setState(() => _showLyricsInput = true);
        // Reset the signal
        Future.microtask(
          () => ref.read(showPasteLyricsProvider.notifier).reset(),
        );
      }
    });

    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            color: AppColors.sakura,
            onPressed: () => showSettingsBottomSheet(context, ref),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Stack(
        children: [
          // ── Gradient base ─────────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.background,
                  AppColors.matcha.withValues(alpha: 0.15),
                  AppColors.background,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // ── Neural ambient background ─────────────────────────────────────
          const NeuralNetworkBackground(),

          // ── Scrollable content ────────────────────────────────────────────
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: CustomScrollView(
                slivers: [
                  // ─── Header ───────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _buildSectionReveal(
                      animation: _section0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 100, 32, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedRevealText(
                              text: l10n.appTitle,
                              style: theme.textTheme.displayLarge?.copyWith(
                                color: AppColors.sakura,
                                fontWeight: FontWeight.w800,
                              ),
                              duration: const Duration(milliseconds: 1100),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.homeSubtitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ─── Analysis Card ────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _buildSectionReveal(
                      animation: _section1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: 12,
                              sigmaY: 12,
                            ),
                            child: AnimatedBuilder(
                              animation: _section1,
                              builder: (context, child) {
                                // Entry glow: bright on arrival, dims to rest.
                                final glow = 1.0 - _section1.value;
                                return Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surface.withValues(
                                      alpha: 0.85,
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: AppColors.sakura.withValues(
                                        alpha: 0.15 + 0.22 * glow,
                                      ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.sakura.withValues(
                                          alpha: 0.06 + 0.20 * glow,
                                        ),
                                        blurRadius: 32 + 28 * glow,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(28),
                                  child: child,
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        l10n.analyzeNewSong,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      PopupMenuButton<String>(
                                        icon: const Icon(
                                          Icons.more_horiz,
                                          color: AppColors.textSecondary,
                                        ),
                                        onSelected: (value) {
                                          if (value == 'paste_lyrics') {
                                            setState(() {
                                              _showLyricsInput =
                                                  !_showLyricsInput;
                                              if (!_showLyricsInput) {
                                                _lyricsController.clear();
                                              }
                                            });
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          PopupMenuItem(
                                            value: 'paste_lyrics',
                                            child: Text(
                                              _showLyricsInput
                                                  ? 'Hide Paste Lyrics'
                                                  : 'Paste Lyrics (Optional)',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),

                                  // Song Title
                                  TextField(
                                    controller: _titleController,
                                    decoration: InputDecoration(
                                      labelText: l10n.songTitleLabel,
                                      hintText: l10n.songTitleHint,
                                      prefixIcon: const Icon(Icons.music_note),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Artist Name
                                  TextField(
                                    controller: _artistController,
                                    decoration: InputDecoration(
                                      labelText: l10n.artistNameLabel,
                                      hintText: l10n.artistNameHint,
                                      prefixIcon: const Icon(Icons.person),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  if (_showLyricsInput) ...[
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: _lyricsController,
                                      maxLines: 5,
                                      minLines: 3,
                                      decoration: const InputDecoration(
                                        labelText: 'Custom Lyrics',
                                        hintText: 'Paste lyrics here...',
                                        alignLabelWithHint: true,
                                      ),
                                    ),
                                  ],

                                  // Target Language Selector
                                  const SizedBox(height: 16),
                                  InkWell(
                                    onTap: () async {
                                      final result =
                                          await showDialog<SupportedLanguage>(
                                            context: context,
                                            builder: (context) =>
                                                const LanguageSearchDialog(),
                                          );
                                      if (result != null) {
                                        await ref
                                            .read(
                                              targetLanguageProvider.notifier,
                                            )
                                            .setLanguage(result.englishName);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 18,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.language,
                                            color: AppColors.sakura,
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  l10n.targetLanguageLabel,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: AppColors
                                                            .textTertiary,
                                                      ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  ref.watch(
                                                    targetLanguageProvider,
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_drop_down,
                                            color: AppColors.textSecondary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 32),

                                  // ─── Neural Pulse Analyze Button ───────────
                                  NeuralPulseButton(
                                    label: l10n.analyzeButton,
                                    onPressed: _handleAnalyze,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ─── SRS Dashboard ─────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _buildSectionReveal(
                      animation: _section2,
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                        child: SrsDashboard(),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 56)),

                  // ─── History Section ───────────────────────────────────────
                  SliverFadeTransition(
                    opacity: _section3,
                    sliver: HomeHistorySliver(
                      onSuggestionTap: _handleSuggestionTap,
                      onHistoryItemTap: _onHistoryItemTap,
                    ),
                  ),

                  // UI Language Settings
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.language,
                          color: AppColors.sakura,
                        ),
                        title: Text(l10n.uiLanguage),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          context.pushNamed('language');
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
