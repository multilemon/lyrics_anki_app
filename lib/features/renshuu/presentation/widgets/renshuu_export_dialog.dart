import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/providers/lyrics_notifier.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_sync_result.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/providers/renshuu_settings_notifier.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/widgets/renshuu_connect_dialog.dart';

Future<void> showRenshuuExportFlow({
  required BuildContext context,
  required WidgetRef ref,
  required AnalysisResult analysis,
  required List<Vocab> selectedVocabs,
  required List<Kanji> selectedKanji,
  required List<Grammar> selectedGrammar,
}) async {
  if (selectedVocabs.isEmpty &&
      selectedKanji.isEmpty &&
      selectedGrammar.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Select at least one Vocabulary, Kanji, or Grammar item to export to Renshuu.',
        ),
      ),
    );
    return;
  }

  final settings = ref.read(renshuuSettingsProvider);
  if (!settings.isConnected) {
    final connected = await showRenshuuConnectDialog(
      context,
      promptForExport: true,
    );
    if (!connected || !context.mounted) return;
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => RenshuuExportDialog(
      analysis: analysis,
      selectedVocabs: selectedVocabs,
      selectedKanji: selectedKanji,
      selectedGrammar: selectedGrammar,
    ),
  );
}

enum _ExportPhase {
  loadingDestinations,
  configure,
  syncing,
  summary,
  error,
}

class RenshuuExportDialog extends ConsumerStatefulWidget {
  const RenshuuExportDialog({
    required this.analysis,
    required this.selectedVocabs,
    required this.selectedKanji,
    required this.selectedGrammar,
    super.key,
  });

  final AnalysisResult analysis;
  final List<Vocab> selectedVocabs;
  final List<Kanji> selectedKanji;
  final List<Grammar> selectedGrammar;

  @override
  ConsumerState<RenshuuExportDialog> createState() =>
      _RenshuuExportDialogState();
}

class _TermExportConfig {
  _TermExportConfig({
    required this.type,
    required this.displayName,
    required this.itemCount,
    required String defaultScheduleName,
  }) : enabled = itemCount > 0,
       scheduleNameController = TextEditingController(
         text: defaultScheduleName,
       );

  final RenshuuTermType type;
  final String displayName;
  final int itemCount;
  final TextEditingController scheduleNameController;
  List<RenshuuDestination> destinations = const [];
  bool enabled;
  bool createNew = true;
  RenshuuDestination? selectedDestination;

  bool get hasItems => itemCount > 0;
  bool get isSelectedForExport => hasItems && enabled;
  bool get isValidForExport =>
      !isSelectedForExport || createNew || selectedDestination != null;

  void dispose() => scheduleNameController.dispose();
}

class _RenshuuExportDialogState extends ConsumerState<RenshuuExportDialog> {
  _ExportPhase _phase = _ExportPhase.loadingDestinations;
  String? _errorMessage;
  bool _isAuthError = false;

  late final Map<RenshuuTermType, _TermExportConfig> _configs;

  // Sync progress & summary
  int _completedItems = 0;
  int _totalItems = 0;
  String _currentLabel = '';

  int _totalAdded = 0;
  int _totalSkipped = 0;
  List<String> _unmatchedItems = const [];
  List<String> _failedItems = const [];
  RenshuuApiUsage? _apiUsage;

  Iterable<_TermExportConfig> get _availableConfigs =>
      _configs.values.where((c) => c.hasItems);

  Iterable<_TermExportConfig> get _selectedConfigs =>
      _configs.values.where((c) => c.isSelectedForExport);

  @override
  void initState() {
    super.initState();
    final baseName = widget.analysis.artist.trim().isNotEmpty
        ? '${widget.analysis.song} - ${widget.analysis.artist}'
        : widget.analysis.song;

    _configs = {
      RenshuuTermType.vocab: _TermExportConfig(
        type: RenshuuTermType.vocab,
        displayName: 'Vocabulary',
        itemCount: widget.selectedVocabs.length,
        defaultScheduleName: '$baseName (Vocab)',
      ),
      RenshuuTermType.kanji: _TermExportConfig(
        type: RenshuuTermType.kanji,
        displayName: 'Kanji',
        itemCount: widget.selectedKanji.length,
        defaultScheduleName: '$baseName (Kanji)',
      ),
      RenshuuTermType.grammar: _TermExportConfig(
        type: RenshuuTermType.grammar,
        displayName: 'Grammar',
        itemCount: widget.selectedGrammar.length,
        defaultScheduleName: '$baseName (Grammar)',
      ),
    };
    _loadDestinations();
  }

  @override
  void dispose() {
    for (final config in _configs.values) {
      config.dispose();
    }
    super.dispose();
  }

  void _setError(String message, {bool isAuthError = false}) {
    if (!mounted) return;
    setState(() {
      _phase = _ExportPhase.error;
      _errorMessage = message;
      _isAuthError = isAuthError;
    });
  }

  Future<void> _loadDestinations() async {
    setState(() {
      _phase = _ExportPhase.loadingDestinations;
      _errorMessage = null;
      _isAuthError = false;
    });

    final apiKey = ref.read(renshuuSettingsProvider).apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      _setError('No Renshuu API key found.', isAuthError: true);
      return;
    }

    final repo = ref.read(renshuuRepositoryProvider);

    try {
      final allDestinations = await repo.fetchAllDestinations(apiKey: apiKey);
      for (final entry in _configs.entries) {
        final list = allDestinations[entry.key] ?? const [];
        entry.value.destinations = list;
        if (list.isNotEmpty) {
          entry.value.selectedDestination = list.first;
        }
      }

      if (!mounted) return;
      setState(() => _phase = _ExportPhase.configure);
    } on RenshuuApiException catch (e) {
      _setError(e.message, isAuthError: e.isAuthError);
    } on Object catch (_) {
      _setError('Failed to load your Renshuu schedules and lists.');
    }
  }

  Future<void> _startExport() async {
    final apiKey = ref.read(renshuuSettingsProvider).apiKey;
    if (apiKey == null || apiKey.isEmpty) return;

    final selectedConfigs = _selectedConfigs.toList();
    if (selectedConfigs.isEmpty) return;

    for (final config in selectedConfigs) {
      if (config.createNew &&
          config.scheduleNameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enter a name for the new ${config.type.name} schedule.',
            ),
          ),
        );
        return;
      }
    }

    final totalCount = selectedConfigs.fold<int>(0, (s, c) => s + c.itemCount);

    setState(() {
      _phase = _ExportPhase.syncing;
      _completedItems = 0;
      _totalItems = totalCount;
      _currentLabel = 'Preparing destination...';
      _totalAdded = 0;
      _totalSkipped = 0;
      _unmatchedItems = const [];
      _failedItems = const [];
      _apiUsage = null;
    });

    final repo = ref.read(renshuuRepositoryProvider);
    var added = 0;
    var skipped = 0;
    final unmatched = <String>[];
    final failed = <String>[];
    RenshuuApiUsage? usage;
    var offset = 0;

    try {
      for (final config in selectedConfigs) {
        final destination = config.createNew
            ? await repo.createSchedule(
                apiKey: apiKey,
                name: config.scheduleNameController.text.trim(),
                termType: config.type,
              )
            : config.selectedDestination!;

        final batchOffset = offset;
        void handleProgress(RenshuuSyncProgress progress) {
          if (!mounted) return;
          setState(() {
            _completedItems = batchOffset + progress.completed;
            _currentLabel = progress.currentLabel.isNotEmpty
                ? '${config.displayName}: ${progress.currentLabel}'
                : 'Finishing ${config.type.name}...';
          });
        }

        final result = await switch (config.type) {
          RenshuuTermType.vocab => repo.syncVocabs(
            apiKey: apiKey,
            destination: destination,
            vocabs: widget.selectedVocabs,
            onProgress: handleProgress,
          ),
          RenshuuTermType.kanji => repo.syncKanji(
            apiKey: apiKey,
            destination: destination,
            kanjiList: widget.selectedKanji,
            onProgress: handleProgress,
          ),
          RenshuuTermType.grammar => repo.syncGrammar(
            apiKey: apiKey,
            destination: destination,
            grammarList: widget.selectedGrammar,
            onProgress: handleProgress,
          ),
        };

        offset += config.itemCount;
        added += result.addedCount;
        skipped += result.skippedCount;
        unmatched.addAll(result.unmatchedItems);
        failed.addAll(result.failedItems);
        usage = result.apiUsage ?? usage;
      }

      if (!mounted) return;
      ref.read(selectionManagerProvider.notifier).clear();
      setState(() {
        _totalAdded = added;
        _totalSkipped = skipped;
        _unmatchedItems = unmatched;
        _failedItems = failed;
        _apiUsage = usage;
        _phase = _ExportPhase.summary;
      });
    } on RenshuuApiException catch (e) {
      _setError(e.message, isAuthError: e.isAuthError);
    } on Object catch (_) {
      _setError('Something went wrong while exporting to Renshuu.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Export to Renshuu',
        style: theme.textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 400,
        child: _buildBody(theme),
      ),
      actions: _buildActions(),
    );
  }

  Widget _buildBody(ThemeData theme) {
    switch (_phase) {
      case _ExportPhase.loadingDestinations:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.sakura),
              SizedBox(height: 16),
              Text('Loading your Renshuu schedules & lists...'),
            ],
          ),
        );

      case _ExportPhase.configure:
        final sections = [
          for (final config in _availableConfigs)
            _DestinationSection(
              title: '${config.displayName} (${config.itemCount})',
              enabled: config.enabled,
              createNew: config.createNew,
              destinations: config.destinations,
              selectedDestination: config.selectedDestination,
              newScheduleController: config.scheduleNameController,
              onEnabledChanged: (enabled) {
                setState(() => config.enabled = enabled);
              },
              onModeChanged: (createNew) {
                setState(() => config.createNew = createNew);
              },
              onDestinationChanged: (dest) {
                setState(() => config.selectedDestination = dest);
              },
            ),
        ];

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose categories to import into Renshuu:',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < sections.length; i++) ...[
                sections[i],
                if (i < sections.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: AppColors.border, height: 1),
                  ),
              ],
            ],
          ),
        );

      case _ExportPhase.syncing:
        final progress = _totalItems > 0
            ? (_completedItems / _totalItems).clamp(0.0, 1.0)
            : null;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Syncing $_completedItems / $_totalItems',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                color: AppColors.sakura,
                backgroundColor: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 12),
              Text(
                _currentLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );

      case _ExportPhase.summary:
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sync Complete',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SummaryRow(
                label: 'Added to Renshuu',
                value: '$_totalAdded',
                valueColor: AppColors.success,
              ),
              if (_totalSkipped > 0)
                _SummaryRow(
                  label: 'Already in destination',
                  value: '$_totalSkipped',
                  valueColor: AppColors.textSecondary,
                ),
              if (_unmatchedItems.isNotEmpty) ...[
                _SummaryRow(
                  label: 'Not found in dictionary',
                  value: '${_unmatchedItems.length}',
                  valueColor: AppColors.sakura,
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _unmatchedItems.join(', '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: _unmatchedItems.join('\n')),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied unmatched items to clipboard.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy Unmatched'),
                  ),
                ),
              ],
              if (_failedItems.isNotEmpty)
                _SummaryRow(
                  label: 'Failed to add',
                  value: '${_failedItems.length}',
                  valueColor: AppColors.error,
                ),
              if (_apiUsage != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Renshuu API usage today: ${_apiUsage!.callsToday} / ${_apiUsage!.dailyAllowance}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        );

      case _ExportPhase.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: AppColors.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage ?? 'An error occurred.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  List<Widget>? _buildActions() {
    switch (_phase) {
      case _ExportPhase.loadingDestinations:
        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ];

      case _ExportPhase.configure:
        final selected = _selectedConfigs;
        final canExport =
            selected.isNotEmpty && selected.every((c) => c.isValidForExport);

        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: canExport ? _startExport : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sakura,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Send to Renshuu'),
          ),
        ];

      case _ExportPhase.syncing:
        return null;

      case _ExportPhase.summary:
        return [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sakura,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Done'),
          ),
        ];

      case _ExportPhase.error:
        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          if (_isAuthError)
            ElevatedButton(
              onPressed: () async {
                final connected = await showRenshuuConnectDialog(context);
                if (connected && mounted) {
                  await _loadDestinations();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sakura,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Update API Key'),
            )
          else
            ElevatedButton(
              onPressed: _loadDestinations,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sakura,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retry'),
            ),
        ];
    }
  }
}

class _DestinationSection extends StatelessWidget {
  const _DestinationSection({
    required this.title,
    required this.enabled,
    required this.createNew,
    required this.destinations,
    required this.selectedDestination,
    required this.newScheduleController,
    required this.onEnabledChanged,
    required this.onModeChanged,
    required this.onDestinationChanged,
  });

  final String title;
  final bool enabled;
  final bool createNew;
  final List<RenshuuDestination> destinations;
  final RenshuuDestination? selectedDestination;
  final TextEditingController newScheduleController;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<bool> onModeChanged;
  final ValueChanged<RenshuuDestination?> onDestinationChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasExisting = destinations.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onEnabledChanged(!enabled),
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: enabled,
                  onChanged: (value) => onEnabledChanged(value ?? false),
                  activeColor: AppColors.sakura,
                  checkColor: AppColors.background,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: enabled ? AppColors.sakura : AppColors.textTertiary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (enabled) ...[
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [
              const ButtonSegment<bool>(
                value: true,
                label: Text('New Schedule'),
              ),
              ButtonSegment<bool>(
                value: false,
                enabled: hasExisting,
                label: const Text('Existing'),
              ),
            ],
            selected: {createNew},
            onSelectionChanged: (selection) {
              onModeChanged(selection.first);
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.sakura.withValues(alpha: 0.2);
                }
                return AppColors.surfaceLight;
              }),
            ),
          ),
          const SizedBox(height: 10),
          if (createNew)
            TextField(
              controller: newScheduleController,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: 'Schedule Name',
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.sakura),
                ),
              ),
            )
          else
            DropdownButtonFormField<RenshuuDestination>(
              initialValue: selectedDestination,
              isExpanded: true,
              dropdownColor: AppColors.surfaceLight,
              decoration: InputDecoration(
                labelText: 'Destination',
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: destinations.map((dest) {
                final tag = dest.kind == RenshuuDestinationKind.schedule
                    ? 'Schedule'
                    : 'List';
                return DropdownMenuItem<RenshuuDestination>(
                  value: dest,
                  child: Text(
                    '[$tag] ${dest.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: onDestinationChanged,
            ),
        ],
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
