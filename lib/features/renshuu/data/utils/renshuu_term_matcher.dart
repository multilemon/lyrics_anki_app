import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';

class RenshuuTermMatcher {
  const RenshuuTermMatcher();

  Map<String, dynamic>? findBestWordMatch(
    List<Map<String, dynamic>> candidates, {
    required String targetWord,
    required String targetReading,
  }) {
    if (candidates.isEmpty) return null;

    final normalizedReading = normalizeKana(targetReading);
    final normalizedWord = normalizeKana(targetWord);

    // 1. Exact match on both kanji_full and hiragana_full.
    for (final c in candidates) {
      final kanji = (c['kanji_full'] ?? '').toString().trim();
      final kana = normalizeKana((c['hiragana_full'] ?? '').toString().trim());
      if (kanji == targetWord &&
          normalizedReading.isNotEmpty &&
          kana == normalizedReading) {
        return c;
      }
    }

    // 2. Exact match on kanji_full.
    final kanjiMatches = candidates
        .where((c) => (c['kanji_full'] ?? '').toString().trim() == targetWord)
        .toList();
    if (kanjiMatches.isNotEmpty) return _preferCommon(kanjiMatches);

    // 3. Exact match in alternate written forms (aforms).
    final altMatches = candidates.where((c) {
      final aforms = c['aforms'];
      if (aforms is! List) return false;
      return aforms.any(
        (form) =>
            form is Map<String, dynamic> &&
            (form['term'] ?? '').toString().trim() == targetWord,
      );
    }).toList();
    if (altMatches.isNotEmpty) return _preferCommon(altMatches);

    // 4. Exact match on hiragana_full (for kana-only words).
    final kanaMatches = candidates.where((c) {
      final kana = normalizeKana((c['hiragana_full'] ?? '').toString().trim());
      return kana == normalizedWord ||
          (normalizedReading.isNotEmpty && kana == normalizedReading);
    }).toList();
    if (kanaMatches.isNotEmpty) return _preferCommon(kanaMatches);

    // 5. Single unambiguous search result.
    if (candidates.length == 1) return candidates.first;

    return null;
  }

  Map<String, dynamic>? findBestGrammarMatch(
    List<Map<String, dynamic>> candidates,
    String query,
  ) {
    if (candidates.isEmpty) return null;

    final normalizedQuery = normalizeKana(query);
    final normalizedEntries = [
      for (final c in candidates)
        (
          candidate: c,
          title: normalizeKana(
            cleanGrammarQuery((c['title_japanese'] ?? '').toString()),
          ),
        ),
    ];

    for (final entry in normalizedEntries) {
      if (entry.title == normalizedQuery) return entry.candidate;
    }

    if (normalizedQuery.isNotEmpty) {
      for (final entry in normalizedEntries) {
        if (entry.title.isNotEmpty &&
            (entry.title.contains(normalizedQuery) ||
                normalizedQuery.contains(entry.title))) {
          return entry.candidate;
        }
      }
    }

    return candidates.first;
  }

  bool isItemPresentInDestination(
    Map<String, dynamic> itemJson,
    RenshuuDestination destination,
  ) {
    final presence = itemJson['presence'];
    if (presence is! Map<String, dynamic>) return false;

    final key = destination.kind == RenshuuDestinationKind.schedule
        ? 'scheds'
        : 'lists';
    final idKey = destination.kind == RenshuuDestinationKind.schedule
        ? 'sched_id'
        : 'list_id';

    final entries = presence[key];
    if (entries is! List) return false;

    for (final entry in entries) {
      if (entry is! Map<String, dynamic>) continue;
      if (entry[idKey]?.toString() == destination.id &&
          (entry['hasWord'] as num?)?.toInt() == 1) {
        return true;
      }
    }
    return false;
  }

  String cleanSearchTerm(String input) {
    return input.replaceAll(RegExp(r'[〜~・\s]+'), '').trim();
  }

  String cleanGrammarQuery(String input) {
    var cleaned = input
        .replaceAll(RegExp(r'\([^)]*\)'), '')
        .replaceAll(RegExp('（[^）]*）'), '')
        .replaceAll(RegExp(r'[A-Za-z0-9.+・〜~～\-/\s]+'), '')
        .trim();
    if (cleaned.isEmpty) {
      cleaned = input.trim();
    }
    return cleaned;
  }

  String normalizeKana(String input) {
    final buffer = StringBuffer();
    for (final codeUnit in input.codeUnits) {
      if (codeUnit >= 0x30A1 && codeUnit <= 0x30F6) {
        buffer.writeCharCode(codeUnit - 0x60);
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  String wordCacheKey(String word, String reading) =>
      '${word.trim()}|${normalizeKana(reading.trim())}';

  Map<String, dynamic> _preferCommon(List<Map<String, dynamic>> matches) {
    return matches.firstWhere(
      (c) => c['is_common'] == true,
      orElse: () => matches.first,
    );
  }
}
