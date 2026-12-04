import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/services/backup_service.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/providers/renshuu_settings_notifier.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/widgets/renshuu_connect_dialog.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/jlpt_level_notifier.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/tts_autoplay_notifier.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/version_provider.dart';
import 'package:lyrics_anki_app/features/settings/presentation/widgets/share_app_dialog.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

void showSettingsBottomSheet(BuildContext parentContext, WidgetRef ref) {
  showModalBottomSheet<void>(
    context: parentContext,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              sheetContext.l10n.settingsTitle,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                color: AppColors.sakura,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Consumer(
              builder: (consumerContext, ref, child) {
                final renshuu = ref.watch(renshuuSettingsProvider);
                return ListTile(
                  leading: Icon(
                    Icons.link_rounded,
                    color: renshuu.isConnected
                        ? AppColors.success
                        : AppColors.sakura,
                  ),
                  title: const Text('Connect Renshuu'),
                  subtitle: Text(
                    renshuu.isConnected
                        ? 'Connected as ${renshuu.profileName ?? 'Renshuu User'}'
                        : 'Set your Renshuu API key to export vocab, kanji & grammar',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    if (!parentContext.mounted) return;
                    showRenshuuConnectDialog(parentContext);
                  },
                );
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.qr_code, color: AppColors.sakura),
              title: const Text('Share App'),
              subtitle: const Text('Show QR Code'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheetContext);
                if (!parentContext.mounted) return;
                showDialog<void>(
                  context: parentContext,
                  builder: (_) => const ShareAppDialog(),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.sakura,
              ),
              title: const Text('Export Backup'),
              subtitle: const Text(
                'Download a JSON backup of your study data',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheetContext);
                if (!parentContext.mounted) return;
                BackupService.exportBackup(parentContext, ref);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.cloud_download_outlined,
                color: AppColors.sakura,
              ),
              title: const Text('Restore Backup'),
              subtitle: const Text(
                'Restore study data from a JSON backup file',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheetContext);
                if (!parentContext.mounted) return;
                _showImportConfirmation(parentContext, ref);
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            Consumer(
              builder: (context, ref, child) {
                final jlptLevel = ref.watch(jlptLevelProvider);
                return ListTile(
                  leading: const Icon(
                    Icons.filter_list_rounded,
                    color: AppColors.sakura,
                  ),
                  title: const Text('JLPT Filter (Hide Known Words)'),
                  subtitle: Text(
                    jlptLevel == 'none'
                        ? 'Showing all words'
                        : 'Hiding words below $jlptLevel',
                  ),
                  trailing: DropdownButton<String>(
                    value: jlptLevel,
                    underline: const SizedBox.shrink(),
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(jlptLevelProvider.notifier).setLevel(value);
                      }
                    },
                    items: [
                      const DropdownMenuItem(
                        value: 'none',
                        child: Text('Show All'),
                      ),
                      for (final level in kJlptLevels)
                        DropdownMenuItem(
                          value: level,
                          child: Text('$level Level'),
                        ),
                    ],
                  ),
                );
              },
            ),
            Consumer(
              builder: (context, ref, child) {
                final autoPlay = ref.watch(ttsAutoplayProvider);
                return SwitchListTile(
                  secondary: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.sakura,
                  ),
                  title: const Text('Auto-Play Pronunciation'),
                  subtitle: const Text('Speak word when card is flipped'),
                  activeThumbColor: AppColors.sakura,
                  value: autoPlay,
                  onChanged: (value) {
                    ref.read(ttsAutoplayProvider.notifier).setAutoplay(value);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            Consumer(
              builder: (context, ref, child) {
                final versionAsync = ref.watch(versionProvider);
                return versionAsync.when(
                  data: (version) => Text(
                    version,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _showImportConfirmation(
  BuildContext context,
  WidgetRef ref,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore Backup?'),
      content: const Text(
        'This will completely overwrite your current settings, '
        'search history, and SRS study list. This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Overwrite & Restore'),
        ),
      ],
    ),
  );

  if ((confirmed ?? false) && context.mounted) {
    await BackupService.importBackup(context, ref);
  }
}
