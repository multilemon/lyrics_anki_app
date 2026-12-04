import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/constants/supported_languages.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/l10n/l10n.dart';

class LanguageSearchDialog extends StatefulWidget {
  const LanguageSearchDialog({super.key});

  @override
  State<LanguageSearchDialog> createState() => _LanguageSearchDialogState();
}

class _LanguageSearchDialogState extends State<LanguageSearchDialog> {
  final _searchController = TextEditingController();
  late List<SupportedLanguage> _filteredLanguages = kTargetLanguages;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filter(String query) {
    final all = kTargetLanguages;
    if (query.isEmpty) {
      setState(() => _filteredLanguages = all);
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredLanguages = all.where((l) {
        return l.englishName.toLowerCase().contains(lowerQuery) ||
            l.nativeName.toLowerCase().contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        child: Column(
          children: [
            Text(
              l10n.selectLanguage,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.searchLanguageHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _filter,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _filteredLanguages.length,
                separatorBuilder: (c, i) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final lang = _filteredLanguages[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(lang.englishName),
                    subtitle: lang.englishName != lang.nativeName
                        ? Text(
                            lang.nativeName,
                            style: const TextStyle(color: AppColors.sakura),
                          )
                        : null,
                    onTap: () => Navigator.pop(context, lang),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
