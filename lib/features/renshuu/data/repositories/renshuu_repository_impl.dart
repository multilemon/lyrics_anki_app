import 'dart:async';

import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/data/mappers/renshuu_response_mapper.dart';
import 'package:lyrics_anki_app/features/renshuu/data/utils/renshuu_term_matcher.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_sync_result.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/repositories/renshuu_repository.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';

class RenshuuRepositoryImpl implements RenshuuRepository {
  RenshuuRepositoryImpl(
    this._client, [
    this._settings,
    this._mapper = const RenshuuResponseMapper(),
    this._matcher = const RenshuuTermMatcher(),
  ]);

  static const _kWordCacheKey = 'renshuu_word_id_cache';
  static const _kGrammarCacheKey = 'renshuu_grammar_id_cache';
  static const _kRequestDelay = Duration(milliseconds: 120);

  final RenshuuApiClient _client;
  final SettingsRepository? _settings;
  final RenshuuResponseMapper _mapper;
  final RenshuuTermMatcher _matcher;

  @override
  Future<RenshuuProfile> verifyApiKey(String apiKey) async {
    final json = await _client.getProfile(apiKey);
    return _mapper.parseProfile(json);
  }

  @override
  Future<Map<RenshuuTermType, List<RenshuuDestination>>> fetchAllDestinations({
    required String apiKey,
  }) async {
    final results = await Future.wait([
      _client.getSchedules(apiKey),
      _client.getLists(apiKey),
    ]);
    return _mapper.parseDestinations(
      schedulesJson: results[0],
      listsJson: results[1],
    );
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
    return _mapper.parseCreatedSchedule(
      json,
      expectedName: trimmedName,
      termType: termType,
    );
  }

  @override
  Future<RenshuuSyncResult> syncVocabs({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Vocab> vocabs,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) {
    return _syncSearchableBatch<Vocab>(
      items: vocabs,
      cacheStorageKey: _kWordCacheKey,
      destination: destination,
      responseListKey: 'words',
      labelOf: (v) => v.word,
      cacheKeyOf: (v) => _matcher.wordCacheKey(
        _matcher.cleanSearchTerm(v.word),
        _matcher.cleanSearchTerm(v.reading),
      ),
      primaryQueryOf: (v) => _matcher.cleanSearchTerm(v.word),
      fallbackQueryOf: (v) => _matcher.cleanSearchTerm(v.reading),
      search: (q) => _client.searchWords(apiKey, q),
      selectBestMatch: (v, candidates, primaryQuery) =>
          _matcher.findBestWordMatch(
            candidates,
            targetWord: primaryQuery,
            targetReading: _matcher.cleanSearchTerm(v.reading),
          ),
      addById: (id) => _client.addWordToDestination(
        apiKey,
        wordId: id,
        destination: destination,
      ),
      onProgress: onProgress,
    );
  }

  @override
  Future<RenshuuSyncResult> syncGrammar({
    required String apiKey,
    required RenshuuDestination destination,
    required List<Grammar> grammarList,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) {
    String queryOf(Grammar g) {
      final cleaned = _matcher.cleanGrammarQuery(g.point);
      return cleaned.isNotEmpty ? cleaned : g.point.trim();
    }

    return _syncSearchableBatch<Grammar>(
      items: grammarList,
      cacheStorageKey: _kGrammarCacheKey,
      destination: destination,
      responseListKey: 'grammar',
      labelOf: (g) => g.point,
      cacheKeyOf: queryOf,
      primaryQueryOf: queryOf,
      fallbackQueryOf: (g) => g.point.trim(),
      search: (q) => _client.searchGrammar(apiKey, q),
      selectBestMatch: (g, candidates, primaryQuery) =>
          _matcher.findBestGrammarMatch(candidates, primaryQuery),
      addById: (id) => _client.addGrammarToDestination(
        apiKey,
        grammarId: id,
        destination: destination,
      ),
      onProgress: onProgress,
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
        if (e.isAuthError || e.isRateLimited) rethrow;
        failed.add(kanji.char);
      } on Object catch (_) {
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

  Future<RenshuuSyncResult> _syncSearchableBatch<T>({
    required List<T> items,
    required String cacheStorageKey,
    required RenshuuDestination destination,
    required String responseListKey,
    required String Function(T item) labelOf,
    required String Function(T item) cacheKeyOf,
    required String Function(T item) primaryQueryOf,
    required String Function(T item) fallbackQueryOf,
    required Future<Map<String, dynamic>> Function(String query) search,
    required Map<String, dynamic>? Function(
      T item,
      List<Map<String, dynamic>> candidates,
      String primaryQuery,
    )
    selectBestMatch,
    required Future<Map<String, dynamic>> Function(String id) addById,
    void Function(RenshuuSyncProgress progress)? onProgress,
  }) async {
    final cache = _loadCache(cacheStorageKey);
    var addedCount = 0;
    var skippedCount = 0;
    final unmatched = <String>[];
    final failed = <String>[];
    RenshuuApiUsage? latestUsage;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final label = labelOf(item);
      onProgress?.call(
        RenshuuSyncProgress(
          completed: i,
          total: items.length,
          currentLabel: label,
        ),
      );

      final cacheKey = cacheKeyOf(item);
      var itemId = cache[cacheKey];
      var alreadyPresent = false;

      try {
        if (itemId == null) {
          final primaryQuery = primaryQueryOf(item);
          final searchResp = await search(primaryQuery);
          latestUsage =
              RenshuuApiClient.parseApiUsage(searchResp) ?? latestUsage;
          var candidates = _mapper.extractList(searchResp, responseListKey);

          final fallbackQuery = fallbackQueryOf(item);
          if (candidates.isEmpty &&
              fallbackQuery.isNotEmpty &&
              fallbackQuery != primaryQuery) {
            await Future<void>.delayed(_kRequestDelay);
            final fallbackResp = await search(fallbackQuery);
            latestUsage =
                RenshuuApiClient.parseApiUsage(fallbackResp) ?? latestUsage;
            candidates = _mapper.extractList(fallbackResp, responseListKey);
          }

          final bestMatch = selectBestMatch(item, candidates, primaryQuery);
          final resolvedId = bestMatch?['id']?.toString();
          if (bestMatch == null || resolvedId == null || resolvedId.isEmpty) {
            unmatched.add(label);
            await Future<void>.delayed(_kRequestDelay);
            continue;
          }

          itemId = resolvedId;
          cache[cacheKey] = itemId;
          alreadyPresent = _matcher.isItemPresentInDestination(
            bestMatch,
            destination,
          );
        }

        if (alreadyPresent) {
          skippedCount++;
        } else {
          await Future<void>.delayed(_kRequestDelay);
          final addResp = await addById(itemId);
          latestUsage = RenshuuApiClient.parseApiUsage(addResp) ?? latestUsage;
          addedCount++;
        }
      } on RenshuuApiException catch (e) {
        if (e.isAuthError || e.isRateLimited) {
          await _saveCache(cacheStorageKey, cache);
          rethrow;
        }
        failed.add(label);
      } on Object catch (_) {
        failed.add(label);
      }

      if (i < items.length - 1) {
        await Future<void>.delayed(_kRequestDelay);
      }
    }

    await _saveCache(cacheStorageKey, cache);

    onProgress?.call(
      RenshuuSyncProgress(
        completed: items.length,
        total: items.length,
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

  Map<String, String> _loadCache(String key) {
    final raw = _settings?.getNullable<Map<dynamic, dynamic>>(key);
    if (raw != null) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return <String, String>{};
  }

  Future<void> _saveCache(String key, Map<String, String> cache) async {
    await _settings?.set<Map<String, String>>(key, cache);
  }
}
