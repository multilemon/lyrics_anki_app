import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:retry/retry.dart';

class LrclibDataSource {
  LrclibDataSource({
    http.Client? client,
    Duration timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _timeout = timeout;

  final http.Client _client;
  final Duration _timeout;

  Future<String?> fetchLyrics({
    required String trackName,
    required String artistName,
  }) async {
    talker.debug('[LRCLIB] lookup: $trackName - $artistName');

    final precise = await _search({
      'track_name': trackName,
      'artist_name': artistName,
    });
    if (precise != null) return precise;

    return _search({'q': '$trackName $artistName'});
  }

  Future<String?> _search(Map<String, String> queryParams) async {
    try {
      final uri = Uri.https('lrclib.net', '/api/search', queryParams);

      final response = await retry(
        () => _client.get(uri).timeout(_timeout),
        retryIf: (e) => e is http.ClientException || e is TimeoutException,
        maxAttempts: 3,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! List<dynamic> || decoded.isEmpty) return null;

        final maps = decoded.whereType<Map<String, dynamic>>().toList();
        if (maps.isEmpty) return null;

        final match = maps.firstWhere(
          (e) => e['instrumental'] == false,
          orElse: () => maps.first,
        );

        final plainLyrics = match['plainLyrics'] as String?;
        final syncedLyrics = match['syncedLyrics'] as String?;
        return (syncedLyrics?.isNotEmpty ?? false) ? syncedLyrics : plainLyrics;
      }

      talker.debug('[LRCLIB] HTTP ${response.statusCode}');
      return null;
    } on Object catch (e) {
      talker.debug('[LRCLIB] Request failed: $e');
      return null;
    }
  }
}
