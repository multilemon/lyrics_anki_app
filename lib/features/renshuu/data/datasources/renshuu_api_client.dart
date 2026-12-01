import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';

class RenshuuApiException implements Exception {
  const RenshuuApiException(
    this.message, {
    this.statusCode,
    this.isAuthError = false,
    this.isRateLimited = false,
  });

  final String message;
  final int? statusCode;
  final bool isAuthError;
  final bool isRateLimited;

  @override
  String toString() => message;
}

class RenshuuApiClient {
  RenshuuApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.renshuu.org/v1';

  final http.Client _client;

  Map<String, String> _headers(String apiKey) => {
    'Authorization': 'Bearer ${apiKey.trim()}',
    'Accept': 'application/json',
  };

  Future<Map<String, dynamic>> getProfile(String apiKey) async {
    final uri = Uri.parse('$_baseUrl/profile');
    final response = await _client.get(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> getSchedules(String apiKey) async {
    final uri = Uri.parse('$_baseUrl/schedule');
    final response = await _client.get(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> createSchedule(
    String apiKey, {
    required String name,
    required String booktype,
  }) async {
    final uri = Uri.parse('$_baseUrl/schedule').replace(
      queryParameters: {
        'name': name,
        'booktype': booktype,
      },
    );
    final response = await _client.put(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> getLists(String apiKey) async {
    final uri = Uri.parse('$_baseUrl/lists');
    final response = await _client.get(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> searchWords(
    String apiKey,
    String query,
  ) async {
    final uri = Uri.parse('$_baseUrl/word/search').replace(
      queryParameters: {
        'value': query,
      },
    );
    final response = await _client.get(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> addWordToDestination(
    String apiKey, {
    required String wordId,
    required RenshuuDestination destination,
  }) async {
    final queryKey = destination.kind == RenshuuDestinationKind.schedule
        ? 'sched_id'
        : 'list_id';
    final uri = Uri.parse('$_baseUrl/word/$wordId').replace(
      queryParameters: {
        queryKey: destination.id,
      },
    );
    final response = await _client.put(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> addKanjiToDestination(
    String apiKey, {
    required String kanji,
    required RenshuuDestination destination,
  }) async {
    final queryKey = destination.kind == RenshuuDestinationKind.schedule
        ? 'sched_id'
        : 'list_id';
    final encodedKanji = Uri.encodeComponent(kanji);
    final uri = Uri.parse('$_baseUrl/kanji/$encodedKanji').replace(
      queryParameters: {
        queryKey: destination.id,
      },
    );
    final response = await _client.put(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> searchGrammar(
    String apiKey,
    String query,
  ) async {
    final uri = Uri.parse('$_baseUrl/grammar/search').replace(
      queryParameters: {
        'value': query,
      },
    );
    final response = await _client.get(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> addGrammarToDestination(
    String apiKey, {
    required String grammarId,
    required RenshuuDestination destination,
  }) async {
    final queryKey = destination.kind == RenshuuDestinationKind.schedule
        ? 'sched_id'
        : 'list_id';
    final uri = Uri.parse('$_baseUrl/grammar/$grammarId').replace(
      queryParameters: {
        queryKey: destination.id,
      },
    );
    final response = await _client.put(uri, headers: _headers(apiKey));
    return _decodeResponse(response);
  }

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
