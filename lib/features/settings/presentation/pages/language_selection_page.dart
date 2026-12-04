import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/constants/supported_languages.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/locale_notifier.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class LanguageSelectionPage extends ConsumerWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLocale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final languages = kUiLanguages;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.uiLanguage),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(
          color: AppColors.sakura,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: AppColors.sakura),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 16),
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          final locale = lang.locale!;
          return _LanguageTile(
            label: lang.englishName == lang.nativeName
                ? lang.nativeName
                : lang.displayLabel,
            value: locale,
            groupValue: currentLocale,
            onChanged: (v) => ref.read(localeProvider.notifier).setLocale(v),
          );
        },
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final Locale value;
  final Locale groupValue;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final isSelected =
        value.languageCode == groupValue.languageCode &&
        value.scriptCode == groupValue.scriptCode;

    return RadioListTile<Locale>(
      value: value,
      groupValue: groupValue,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      title: Text(label),
      activeColor: AppColors.sakura,
      selected: isSelected,
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }
}
