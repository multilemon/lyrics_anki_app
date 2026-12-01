/// Extracts a canonical JLPT level (`N1`–`N5`) from strings like `"N3"`,
/// `" N3 "`, or `"JLPT N3"`. Returns `null` if no JLPT level is present.
String? normalizeJlptLevel(String level) {
  final clean = level.trim().toUpperCase();
  if (clean.isEmpty) return null;
  final match =
      RegExp(r'\bN([1-5])\b').firstMatch(clean) ??
      RegExp('N([1-5])').firstMatch(clean);
  if (match != null) {
    return 'N${match.group(1)}';
  }
  return null;
}

/// Returns the canonical JLPT level for a vocab item, falling back to [jlptK]
/// if [jlptV] was mistakenly populated with a part-of-speech string (e.g. "Noun").
String? effectiveVocabJlpt(String jlptV, String jlptK) {
  return normalizeJlptLevel(jlptV) ?? normalizeJlptLevel(jlptK);
}

int? getJlptRank(String level) {
  switch (normalizeJlptLevel(level)) {
    case 'N5':
      return 5;
    case 'N4':
      return 4;
    case 'N3':
      return 3;
    case 'N2':
      return 2;
    case 'N1':
      return 1;
    default:
      return null;
  }
}

bool shouldShowJlpt(String level, String userJlptLevel) {
  if (userJlptLevel == 'none') return true;
  final userRank = getJlptRank(userJlptLevel);
  final itemRank = getJlptRank(level);
  if (userRank == null) return true;
  if (itemRank == null) return true;
  return itemRank <= userRank;
}
