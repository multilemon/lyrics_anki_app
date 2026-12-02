import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:lyrics_anki_app/core/providers/hive_provider.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_sync_result.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'renshuu_repository_impl.g.dart';

@Riverpod(keepAlive: true)
RenshuuApiClient renshuuApiClient(Ref ref) {
  return RenshuuApiClient();
}

@Riverpod(keepAlive: true)
RenshuuRepository renshuuRepository(Ref ref) {
  final client = ref.watch(renshuuApiClientProvider);
  final settingsBox = ref.watch(settingsBoxProvider);
  return RenshuuRepositoryImpl(client, settingsBox);
}

class RenshuuRepositoryImpl implements RenshuuRepository {
  RenshuuRepositoryImpl(this._client, this._settingsBox);

  static const _kWordCacheKey = 'renshuu_word_id_cache';
  static const _kGrammarCacheKey = 'renshuu_grammar_id_cache';
  static const _kRequestDelay = Duration(milliseconds: 120);

  final RenshuuApiClient _client;
  final Box<dynamic>? _settingsBox;

  @override
  Future<RenshuuProfile> verifyApiKey(String apiKey) async {
    final json = await _client.getProfile(apiKey);
    final rawId = json['id'];
    final id = rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0;
    final realName = (json['real_name'] ?? '').toString().trim();
    final adventureLevel = (json['adventure_level'] as num?)?.toInt() ?? 0;

    return RenshuuProfile(
      id: id,
      realName: realName.isEmpty ? 'Renshuu User' : realName,
      adventureLevel: adventureLevel,
      kao: json['kao']?.toString(),
      apiUsage: RenshuuApiClient.parseApiUsage(json),
    );
  }

  @override
  Future<List<RenshuuDestination>> fetchDestinations({
    required String apiKey,
    required RenshuuTermType termType,
  }) async {
    final all = await fetchAllDestinations(apiKey: apiKey);
    return all[termType] ?? const [];
  }

  @override
  Future<Map<RenshuuTermType, List<RenshuuDestination>>> fetchAllDestinations({
    required String apiKey,
  }) async {
    final grouped = <RenshuuTermType, List<RenshuuDestination>>{
      RenshuuTermType.vocab: <RenshuuDestination>[],
      RenshuuTermType.kanji: <RenshuuDestination>[],
      RenshuuTermType.grammar: <RenshuuDestination>[],
    };

    // Fetch schedules & lists once for all term types
    final results = await Future.wait([
      _client.getSchedules(apiKey),
      _client.getLists(apiKey),
    ]);

    final schedulesJson = results[0];
    final listsJson = results[1];

    // Parse schedules
    final rawSchedules = schedulesJson['schedules'];
    if (rawSchedules is List) {
      for (final item in rawSchedules) {
        if (item is! Map<String, dynamic>) continue;
        final termType = _parseTermType(item['booktype']?.toString());
        if (termType == null) continue;

        final id = item['id']?.toString();
        final name = item['name']?.toString();
        if (id == null || id.isEmpty || name == null || name.isEmpty) continue;

        final terms = item['terms'];
        final totalCount = terms is Map<String, dynamic>
            ? (terms['total_count'] as num?)?.toInt() ?? 0
            : 0;

        grouped[termType]!.add(
          RenshuuDestination(
            id: id,
            name: name,
            termType: termType,
            kind: RenshuuDestinationKind.schedule,
            isFrozen: (item['is_frozen'] as num?)?.toInt() == 1,
            termCount: totalCount,
          ),
        );
      }
    }

    // Parse user lists
    final rawTermTypeGroups = listsJson['termtype_groups'];
    if (rawTermTypeGroups is List) {
      for (final typeGroup in rawTermTypeGroups) {
        if (typeGroup is! Map<String, dynamic>) continue;
        final termType = _parseTermType(typeGroup['termtype']?.toString());
        if (termType == null) continue;

        final groups = typeGroup['groups'];
        if (groups is! List) continue;
        for (final group in groups) {
          if (group is! Map<String, dynamic>) continue;
          final groupTitle = group['group_title']?.toString();
          final lists = group['lists'];
          if (lists is! List) continue;

          for (final listItem in lists) {
            if (listItem is! Map<String, dynamic>) continue;
            final listId = listItem['list_id']?.toString();
            final title = listItem['title']?.toString();
            if (listId == null ||
                listId.isEmpty ||
                title == null ||
                title.isEmpty) {
              continue;
            }
            grouped[termType]!.add(
              RenshuuDestination(
                id: listId,
                name: title,
                termType: termType,
                kind: RenshuuDestinationKind.list,
                termCount: (listItem['num_terms'] as num?)?.toInt() ?? 0,
                groupTitle: groupTitle,
              ),
            );
          }
        }
      }
    }

    return grouped;
  }

  @override
  Future<RenshuuDestination> createSchedule({
    required String apiKey,
    required String name,
    required RenshuuTermType termType,
  }) async {
    final trimmedName = name.trim();
    final json = await _client.createSchedule(
      apiKey,
      name: trimmedName,
      booktype: termType.name,
    );

    final rawSchedules = json['schedules'];
    if (rawSchedules is List && rawSchedules.isNotEmpty) {
      Map<String, dynamic>? matched;
      for (final item in rawSchedules) {
        if (item is Map<String, dynamic> &&
            item['name']?.toString() == trimmedName &&
            _parseTermType(item['booktype']?.toString()) == termType) {
          matched = item;
        }
      }
      matched ??= rawSchedules.last is Map<String, dynamic>
          ? rawSchedules.last as Map<String, dynamic>
          : null;

      if (matched != null && matched['id'] != null) {
        return RenshuuDestination(
          id: matched['id'].toString(),
          name: matched['name']?.toString() ?? trimmedName,
          termType: termType,
          kind: RenshuuDestinationKind.schedule,
        );
      }
    }

    throw const RenshuuApiException(
      'Schedule was created, but Renshuu did not return its ID.',
    );
  }

  @override
  Future<RenshuuSyncResult> syncVocabs({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Vocab> vocabs,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) async {
    final cache = _loadCache(_kWordCacheKey);
    var addedCount = 0;
    var skippedCount = 0;
    final unmatched = <String>[];
    final failed = <String>[];
    RenshuuApiUsage? latestUsage;

    for (var i = 0; i < vocabs.length; i++) {
      final vocab = vocabs[i];
      onProgress?.call(
        RenshuuSyncProgress(
          completed: i,
          total: vocabs.length,
          currentLabel: vocab.word,
        ),
      );

      final cleanedWord = _cleanSearchTerm(vocab.word);
      final cleanedReading = _cleanSearchTerm(vocab.reading);
      final cacheKey = _wordCacheKey(cleanedWord, cleanedReading);
      var wordId = cache[cacheKey];
      var alreadyPresent = false;

      try {
        if (wordId == null) {
          final searchResp = await _client.searchWords(apiKey, cleanedWord);
          latestUsage =
              RenshuuApiClient.parseApiUsage(searchResp) ?? latestUsage;
          var words = _extractList(searchResp, 'words');

          // Fallback search by reading if kanji search returned nothing
          if (words.isEmpty &&
              cleanedReading.isNotEmpty &&
              cleanedReading != cleanedWord) {
            await Future<void>.delayed(_kRequestDelay);
            final fallbackResp = await _client.searchWords(
              apiKey,
              cleanedReading,
            );
            latestUsage =
                RenshuuApiClient.parseApiUsage(fallbackResp) ?? latestUsage;
            words = _extractList(fallbackResp, 'words');
          }

          final bestMatch = _findBestWordMatch(
            words,
            targetWord: cleanedWord,
            targetReading: cleanedReading,
          );
          if (bestMatch == null) {
            unmatched.add(vocab.word);
            await Future<void>.delayed(_kRequestDelay);
            continue;
          }

          wordId = bestMatch['id']?.toString();
          if (wordId == null || wordId.isEmpty) {
            unmatched.add(vocab.word);
            await Future<void>.delayed(_kRequestDelay);
            continue;
          }

          cache[cacheKey] = wordId;
          alreadyPresent = _isItemPresentInDestination(bestMatch, destination);
        }

        if (alreadyPresent) {
          skippedCount++;
        } else {
          await Future<void>.delayed(_kRequestDelay);
          final addResp = await _client.addWordToDestination(
            apiKey,
            wordId: wordId,
            destination: destination,
          );
          latestUsage = RenshuuApiClient.parseApiUsage(addResp) ?? latestUsage;
          addedCount++;
        }
      } on RenshuuApiException catch (e) {
        if (e.isAuthError || e.isRateLimited) {
          await _saveCache(_kWordCacheKey, cache);
          rethrow;
        }
        failed.add(vocab.word);
      } catch (_) {
        failed.add(vocab.word);
      }

      if (i < vocabs.length - 1) {
        await Future<void>.delayed(_kRequestDelay);
      }
    }

    await _saveCache(_kWordCacheKey, cache);

    onProgress?.call(
      RenshuuSyncProgress(
        completed: vocabs.length,
        total: vocabs.length,
        currentLabel: '',
      ),
    );

    return RenshuuSyncResult(
      addedCount: addedCount,
      skippedCount: skippedCount,
      unmatchedItems: unmatched,
      failedItems: failed,
      apiUsage: latestUsage,
    );
  }

  @override
  Future<RenshuuSyncResult> syncKanji({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Kanji> kanjiList,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) async {
    var addedCount = 0;
    final failed = <String>[];
    RenshuuApiUsage? latestUsage;

    for (var i = 0; i < kanjiList.length; i++) {
      final kanji = kanjiList[i];
      onProgress?.call(
        RenshuuSyncProgress(
          completed: i,
          total: kanjiList.length,
          currentLabel: kanji.char,
        ),
      );

      try {
        final addResp = await _client.addKanjiToDestination(
          apiKey,
          kanji: kanji.char,
          destination: destination,
        );
        latestUsage = RenshuuApiClient.parseApiUsage(addResp) ?? latestUsage;
        addedCount++;
      } on RenshuuApiException catch (e) {
        if (e.isAuthError || e.isRateLimited) {
          rethrow;
        }
        failed.add(kanji.char);
      } catch (_) {
        failed.add(kanji.char);
      }

      if (i < kanjiList.length - 1) {
        await Future<void>.delayed(_kRequestDelay);
      }
    }

    onProgress?.call(
      RenshuuSyncProgress(
        completed: kanjiList.length,
        total: kanjiList.length,
        currentLabel: '',
      ),
    );

    return RenshuuSyncResult(
      addedCount: addedCount,
      failedItems: failed,
      apiUsage: latestUsage,
    );
  }

  @override
  Future<RenshuuSyncResult> syncGrammar({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Grammar> grammarList,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) async {
    final cache = _loadCache(_kGrammarCacheKey);
    var addedCount = 0;
    var skippedCount = 0;
    final unmatched = <String>[];
    final failed = <String>[];
    RenshuuApiUsage? latestUsage;

    for (var i = 0; i < grammarList.length; i++) {
      final grammar = grammarList[i];
      onProgress?.call(
        RenshuuSyncProgress(
          completed: i,
          total: grammarList.length,
          currentLabel: grammar.point,
        ),
      );

      final cleanedQuery = _cleanGrammarQuery(grammar.point);
      final cacheKey = cleanedQuery.isNotEmpty
          ? cleanedQuery
          : grammar.point.trim();
      var grammarId = cache[cacheKey];
      var alreadyPresent = false;

      try {
        if (grammarId == null) {
          final primaryQuery = cleanedQuery.isNotEmpty
              ? cleanedQuery
              : grammar.point.trim();
          final searchResp = await _client.searchGrammar(apiKey, primaryQuery);
          latestUsage =
              RenshuuApiClient.parseApiUsage(searchResp) ?? latestUsage;
          var candidates = _extractList(searchResp, 'grammar');

          // Fallback to raw point string if cleaned query returned nothing
          if (candidates.isEmpty &&
              grammar.point.trim().isNotEmpty &&
              grammar.point.trim() != primaryQuery) {
            await Future<void>.delayed(_kRequestDelay);
            final fallbackResp = await _client.searchGrammar(
              apiKey,
              grammar.point.trim(),
            );
            latestUsage =
                RenshuuApiClient.parseApiUsage(fallbackResp) ?? latestUsage;
            candidates = _extractList(fallbackResp, 'grammar');
          }

          final bestMatch = _findBestGrammarMatch(candidates, primaryQuery);
          if (bestMatch == null) {
            unmatched.add(grammar.point);
            await Future<void>.delayed(_kRequestDelay);
            continue;
          }

          grammarId = bestMatch['id']?.toString();
          if (grammarId == null || grammarId.isEmpty) {
            unmatched.add(grammar.point);
            await Future<void>.delayed(_kRequestDelay);
            continue;
          }

          cache[cacheKey] = grammarId;
          alreadyPresent = _isItemPresentInDestination(bestMatch, destination);
        }

        if (alreadyPresent) {
          skippedCount++;
        } else {
          await Future<void>.delayed(_kRequestDelay);
          final addResp = await _client.addGrammarToDestination(
            apiKey,
            grammarId: grammarId,
            destination: destination,
          );
          latestUsage = RenshuuApiClient.parseApiUsage(addResp) ?? latestUsage;
          addedCount++;
        }
      } on RenshuuApiException catch (e) {
        if (e.isAuthError || e.isRateLimited) {
          await _saveCache(_kGrammarCacheKey, cache);
          rethrow;
        }
        failed.add(grammar.point);
      } catch (_) {
        failed.add(grammar.point);
      }

      if (i < grammarList.length - 1) {
        await Future<void>.delayed(_kRequestDelay);
      }
    }

    await _saveCache(_kGrammarCacheKey, cache);

    onProgress?.call(
      RenshuuSyncProgress(
        completed: grammarList.length,
        total: grammarList.length,
        currentLabel: '',
      ),
    );

    return RenshuuSyncResult(
      addedCount: addedCount,
      skippedCount: skippedCount,
      unmatchedItems: unmatched,
      failedItems: failed,
      apiUsage: latestUsage,
    );
  }

  RenshuuTermType? _parseTermType(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'vocab':
      case 'word':
        return RenshuuTermType.vocab;
      case 'kanji':
        return RenshuuTermType.kanji;
      case 'grammar':
        return RenshuuTermType.grammar;
      default:
        return null;
    }
  }

  List<Map<String, dynamic>> _extractList(
    Map<String, dynamic> response,
    String key,
  ) {
    final raw = response[key];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  Map<String, dynamic>? _findBestWordMatch(
    List<Map<String, dynamic>> candidates, {
    required String targetWord,
    required String targetReading,
  }) {
    if (candidates.isEmpty) return null;

    final normalizedReading = _normalizeKana(targetReading);
    final normalizedWord = _normalizeKana(targetWord);

    // 1. Exact match on both kanji_full and hiragana_full
    for (final c in candidates) {
      final kanji = (c['kanji_full'] ?? '').toString().trim();
      final kana = _normalizeKana((c['hiragana_full'] ?? '').toString().trim());
      if (kanji == targetWord &&
          normalizedReading.isNotEmpty &&
          kana == normalizedReading) {
        return c;
      }
    }

    // 2. Exact match on kanji_full (prefer common words)
    final kanjiMatches = candidates.where((c) {
      return (c['kanji_full'] ?? '').toString().trim() == targetWord;
    }).toList();
    if (kanjiMatches.isNotEmpty) {
      return kanjiMatches.firstWhere(
        (c) => c['is_common'] == true,
        orElse: () => kanjiMatches.first,
      );
    }

    // 3. Exact match in alternate written forms (aforms)
    final altMatches = candidates.where((c) {
      final aforms = c['aforms'];
      if (aforms is! List) return false;
      for (final form in aforms) {
        if (form is Map<String, dynamic> &&
            (form['term'] ?? '').toString().trim() == targetWord) {
          return true;
        }
      }
      return false;
    }).toList();
    if (altMatches.isNotEmpty) {
      return altMatches.firstWhere(
        (c) => c['is_common'] == true,
        orElse: () => altMatches.first,
      );
    }

    // 4. Exact match on hiragana_full (for kana-only words)
    final kanaMatches = candidates.where((c) {
      final kana = _normalizeKana((c['hiragana_full'] ?? '').toString().trim());
      return kana == normalizedWord ||
          (normalizedReading.isNotEmpty && kana == normalizedReading);
    }).toList();
    if (kanaMatches.isNotEmpty) {
      return kanaMatches.firstWhere(
        (c) => c['is_common'] == true,
        orElse: () => kanaMatches.first,
      );
    }

    // 5. If Renshuu returned a single clear result for this exact search, use it
    if (candidates.length == 1) {
      return candidates.first;
    }

    return null;
  }

  Map<String, dynamic>? _findBestGrammarMatch(
    List<Map<String, dynamic>> candidates,
    String query,
  ) {
    if (candidates.isEmpty) return null;

    final normalizedQuery = _normalizeKana(query);

    // 1. Exact match on cleaned title_japanese
    for (final c in candidates) {
      final titleJp = _normalizeKana(
        _cleanGrammarQuery((c['title_japanese'] ?? '').toString()),
      );
      if (titleJp == normalizedQuery) {
        return c;
      }
    }

    // 2. Substring match on title_japanese
    for (final c in candidates) {
      final titleJp = _normalizeKana(
        _cleanGrammarQuery((c['title_japanese'] ?? '').toString()),
      );
      if (titleJp.isNotEmpty &&
          normalizedQuery.isNotEmpty &&
          (titleJp.contains(normalizedQuery) ||
              normalizedQuery.contains(titleJp))) {
        return c;
      }
    }

    // 3. Fall back to Renshuu's top-ranked grammar search result
    return candidates.first;
  }

  bool _isItemPresentInDestination(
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

  String _cleanSearchTerm(String input) {
    return input.replaceAll(RegExp(r'[〜~・\s]+'), '').trim();
  }

  /// Strips grammar notation like "V.", "N+", "〜", parentheses, and ASCII
  /// labels so Renshuu's grammar search receives the core Japanese expression.
  String _cleanGrammarQuery(String input) {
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

  /// Normalizes Katakana to Hiragana so reading comparisons match cleanly.
  String _normalizeKana(String input) {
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

  String _wordCacheKey(String word, String reading) =>
      '${word.trim()}|${_normalizeKana(reading.trim())}';

  Map<String, String> _loadCache(String key) {
    final raw = _settingsBox?.get(key);
    if (raw is Map) {
      return raw.map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      );
    }
    return <String, String>{};
  }

  Future<void> _saveCache(String key, Map<String, String> cache) async {
    await _settingsBox?.put(key, cache);
  }
}
