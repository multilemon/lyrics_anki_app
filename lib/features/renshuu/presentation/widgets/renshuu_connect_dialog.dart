import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/providers/renshuu_settings_notifier.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> showRenshuuConnectDialog(
  BuildContext context, {
  bool promptForExport = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => RenshuuConnectDialog(promptForExport: promptForExport),
  );
  return result ?? false;
}

class RenshuuConnectDialog extends ConsumerStatefulWidget {
  const RenshuuConnectDialog({
    this.promptForExport = false,
    super.key,
  });

  final bool promptForExport;

  @override
  ConsumerState<RenshuuConnectDialog> createState() =>
      _RenshuuConnectDialogState();
}

class _RenshuuConnectDialogState extends ConsumerState<RenshuuConnectDialog> {
  final _keyController = TextEditingController();
  bool _obscureKey = true;
  bool _isVerifying = false;
  String? _errorMessage;

  static final Uri _renshuuApiDocsUri = Uri.parse(
    'https://api.renshuu.org/docs/',
  );

  @override
  void initState() {
    super.initState();
    final existingKey = ref.read(renshuuSettingsProvider).apiKey;
    if (existingKey != null) {
      _keyController.text = existingKey;
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      setState(() {
        _errorMessage = 'Please paste your Renshuu API key.';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final profile = await ref
          .read(renshuuSettingsProvider.notifier)
          .connect(key);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected to Renshuu as ${profile.realName}!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } on RenshuuApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not reach Renshuu. Please check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  Future<void> _disconnect() async {
    await ref.read(renshuuSettingsProvider.notifier).disconnect();
    _keyController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Disconnected from Renshuu.')),
    );
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(renshuuSettingsProvider);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.sakura.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.link_rounded,
              color: AppColors.sakura,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Connect Renshuu',
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.promptForExport && !settings.isConnected) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.sakura.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.sakura.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  'Enter your Renshuu API key once to export selected vocabulary and kanji directly to your Renshuu schedules or lists.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (settings.isConnected) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Connected as ${settings.profileName ?? 'Renshuu User'}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              'How to find your API key:',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.sakura,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '1. Log in to renshuu.org and open Tools → Renshuu API.\n'
              '2. Generate or copy your personal API key.\n'
              '3. Paste it below. Your key is stored locally on this device only.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  foregroundColor: AppColors.sakura,
                ),
                onPressed: () => launchUrl(
                  _renshuuApiDocsUri,
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Open Renshuu API Docs'),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _keyController,
              obscureText: _obscureKey,
              enabled: !_isVerifying,
              autocorrect: false,
              enableSuggestions: false,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: 'Renshuu API Key',
                hintText: 'Paste your API key here',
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
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() => _obscureKey = !_obscureKey);
                  },
                ),
              ),
              onSubmitted: (_) => _connect(),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (settings.isConnected)
          TextButton(
            onPressed: _isVerifying ? null : _disconnect,
            child: const Text(
              'Disconnect',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        TextButton(
          onPressed: _isVerifying ? null : () => Navigator.pop(context, false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _isVerifying ? null : _connect,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.sakura,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isVerifying
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.background,
                  ),
                )
              : Text(settings.isConnected ? 'Update Key' : 'Verify & Connect'),
        ),
      ],
    );
  }
}
