import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';

class RenshuuDestinationSection extends StatelessWidget {
  const RenshuuDestinationSection({
    required this.title,
    required this.enabled,
    required this.createNew,
    required this.destinations,
    required this.selectedDestination,
    required this.newScheduleController,
    required this.onEnabledChanged,
    required this.onModeChanged,
    required this.onDestinationChanged,
    super.key,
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

class RenshuuSyncSummaryView extends StatelessWidget {
  const RenshuuSyncSummaryView({
    required this.totalAdded,
    required this.totalSkipped,
    required this.unmatchedItems,
    required this.failedItems,
    this.apiUsage,
    super.key,
  });

  final int totalAdded;
  final int totalSkipped;
  final List<String> unmatchedItems;
  final List<String> failedItems;
  final RenshuuApiUsage? apiUsage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            value: '$totalAdded',
            valueColor: AppColors.success,
          ),
          if (totalSkipped > 0)
            _SummaryRow(
              label: 'Already in destination',
              value: '$totalSkipped',
              valueColor: AppColors.textSecondary,
            ),
          if (unmatchedItems.isNotEmpty) ...[
            _SummaryRow(
              label: 'Not found in dictionary',
              value: '${unmatchedItems.length}',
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
                unmatchedItems.join(', '),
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
                    ClipboardData(text: unmatchedItems.join('\n')),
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
          if (failedItems.isNotEmpty)
            _SummaryRow(
              label: 'Failed to add',
              value: '${failedItems.length}',
              valueColor: AppColors.error,
            ),
          if (apiUsage != null) ...[
            const SizedBox(height: 10),
            Text(
              'Renshuu API usage today: '
              '${apiUsage!.callsToday} / ${apiUsage!.dailyAllowance}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ],
      ),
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
