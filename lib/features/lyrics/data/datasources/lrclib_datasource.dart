import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:retry/retry.dart';

class LrclibDataSource {
  LrclibDataSource({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String?> fetchLyrics({
    required String trackName,
    required String artistName,
  }) async {
    debugPrint('[LRCLIB] trackName: $trackName');
    debugPrint('[LRCLIB] artistName: $artistName');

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
      debugPrint('[LRCLIB] Request: $uri');

      final response = await retry(
        () => _client.get(uri),
        retryIf: (e) => e is http.ClientException || e is TimeoutException,
        maxAttempts: 3,
      );

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        if (list.isEmpty) return null;

        final match =
            list.firstWhere(
                  (e) => (e as Map<String, dynamic>)['instrumental'] == false,
                  orElse: () => list.first,
                )
                as Map<String, dynamic>;

        final plainLyrics = match['plainLyrics'] as String?;
        final syncedLyrics = match['syncedLyrics'] as String?;
        return (syncedLyrics?.isNotEmpty ?? false) ? syncedLyrics : plainLyrics;
      }

      debugPrint(
        '[LRCLIB] Error Response: ${response.statusCode} - ${response.body}',
      );
      return null;
    } on Exception catch (e) {
      debugPrint('[LRCLIB] Request Failed: $e');
      return null;
    }
  }
}
