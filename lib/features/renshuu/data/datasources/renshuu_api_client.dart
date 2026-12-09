import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';

class RenshuuApiClient {
  RenshuuApiClient({
    http.Client? client,
    Duration timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _timeout = timeout;

  static const _baseUrl = 'https://api.renshuu.org/v1';

  final http.Client _client;
  final Duration _timeout;

  Map<String, String> _headers(String apiKey) => {
    'Authorization': 'Bearer ${apiKey.trim()}',
    'Accept': 'application/json',
  };

  Map<String, String> _destinationQueryParam(RenshuuDestination destination) {
    final key = destination.kind == RenshuuDestinationKind.schedule
        ? 'sched_id'
        : 'list_id';
    return {key: destination.id};
  }

  Future<Map<String, dynamic>> _get(
    String apiKey,
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: queryParameters,
    );
    final response = await _client
        .get(uri, headers: _headers(apiKey))
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> _put(
    String apiKey,
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: queryParameters,
    );
    final response = await _client
        .put(uri, headers: _headers(apiKey))
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> getProfile(String apiKey) =>
      _get(apiKey, '/profile');

  Future<Map<String, dynamic>> getSchedules(String apiKey) =>
      _get(apiKey, '/schedule');

  Future<Map<String, dynamic>> createSchedule(
    String apiKey, {
    required String name,
    required String booktype,
  }) => _put(
    apiKey,
    '/schedule',
    queryParameters: {'name': name, 'booktype': booktype},
  );

  Future<Map<String, dynamic>> getLists(String apiKey) =>
      _get(apiKey, '/lists');

  Future<Map<String, dynamic>> searchWords(String apiKey, String query) =>
      _get(apiKey, '/word/search', queryParameters: {'value': query});

  Future<Map<String, dynamic>> addWordToDestination(
    String apiKey, {
    required String wordId,
    required RenshuuDestination destination,
  }) => _put(
    apiKey,
    '/word/${Uri.encodeComponent(wordId)}',
    queryParameters: _destinationQueryParam(destination),
  );

  Future<Map<String, dynamic>> addKanjiToDestination(
    String apiKey, {
    required String kanji,
    required RenshuuDestination destination,
  }) => _put(
    apiKey,
    '/kanji/${Uri.encodeComponent(kanji)}',
    queryParameters: _destinationQueryParam(destination),
  );

  Future<Map<String, dynamic>> searchGrammar(String apiKey, String query) =>
      _get(apiKey, '/grammar/search', queryParameters: {'value': query});

  Future<Map<String, dynamic>> addGrammarToDestination(
    String apiKey, {
    required String grammarId,
    required RenshuuDestination destination,
  }) => _put(
    apiKey,
    '/grammar/${Uri.encodeComponent(grammarId)}',
    queryParameters: _destinationQueryParam(destination),
  );

  static RenshuuApiUsage? parseApiUsage(Map<String, dynamic> json) {
    final raw = json['api_usage'];
    if (raw is Map<String, dynamic>) {
      final calls = (raw['calls_today'] as num?)?.toInt();
      final allowance = (raw['daily_allowance'] as num?)?.toInt();
      if (calls != null && allowance != null) {
        return RenshuuApiUsage(
          callsToday: calls,
          dailyAllowance: allowance,
        );
      }
    }
    return null;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    var body = <String, dynamic>{};
    if (response.bodyBytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } catch (_) {
        // Non-JSON body; handled by status code check below.
      }
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw RenshuuApiException(
        'Invalid Renshuu API key. Please check your key in Settings.',
        statusCode: response.statusCode,
        isAuthError: true,
      );
    }

    if (response.statusCode == 429) {
      throw RenshuuApiException(
        'Daily Renshuu API limit reached. Please try again tomorrow.',
        statusCode: response.statusCode,
        isRateLimited: true,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final apiError = body['error']?.toString() ?? body['message']?.toString();
      throw RenshuuApiException(
        apiError ?? 'Renshuu API error (HTTP ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    return body;
  }
}
