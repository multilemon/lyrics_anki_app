import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_service.g.dart';

abstract interface class AnalyticsService {
  Future<void> logSongAnalysis({
    required String songTitle,
    required String artist,
    required String language,
  });

  Future<void> logAnalysisComplete({
    required String songTitle,
    required String artist,
    required int vocabCount,
    required int grammarCount,
    required int kanjiCount,
    required int durationMs,
  });

  Future<void> logExport({
    required String songTitle,
    required String artist,
    required String level,
    required int vocabCount,
    required int grammarCount,
    required int kanjiCount,
  });

  Future<void> logItemView({
    required String type,
    required String item,
    required String source,
  });

  Future<void> logError(String error, [String? context]);
}

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService([FirebaseAnalytics? analytics])
    : _analytics = analytics;

  FirebaseAnalytics? _analytics;

  FirebaseAnalytics get _instance => _analytics ??= FirebaseAnalytics.instance;

  @override
  Future<void> logSongAnalysis({
    required String songTitle,
    required String artist,
    required String language,
  }) {
    return _logEvent('search_song', {
      'search_term': '$songTitle $artist',
      'song_title': songTitle,
      'artist': artist,
      'language': language,
    });
  }

  @override
  Future<void> logAnalysisComplete({
    required String songTitle,
    required String artist,
    required int vocabCount,
    required int grammarCount,
    required int kanjiCount,
    required int durationMs,
  }) {
    return _logEvent('analysis_complete', {
      'song_title': songTitle,
      'artist': artist,
      'vocab_count': vocabCount,
      'grammar_count': grammarCount,
      'kanji_count': kanjiCount,
      'total_items': vocabCount + grammarCount + kanjiCount,
      'duration_ms': durationMs,
    });
  }

  @override
  Future<void> logExport({
    required String songTitle,
    required String artist,
    required String level,
    required int vocabCount,
    required int grammarCount,
    required int kanjiCount,
  }) {
    return _logEvent('export_anki', {
      'song_title': songTitle,
      'artist': artist,
      'jlpt_level': level,
      'vocab_count': vocabCount,
      'grammar_count': grammarCount,
      'kanji_count': kanjiCount,
      'card_count': vocabCount + grammarCount + kanjiCount,
    });
  }

  @override
  Future<void> logItemView({
    required String type,
    required String item,
    required String source,
  }) async {
    final parameters = <String, Object>{
      'content_type': type,
      'item_id': item,
      'method': source,
    };

    _logToConsole('select_content', parameters);

    try {
      await _instance.logSelectContent(
        contentType: type,
        itemId: item,
      );
      await _instance.logEvent(
        name: 'view_item_detail',
        parameters: parameters,
      );
    } on Object catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  @override
  Future<void> logError(String error, [String? context]) {
    return _logEvent('app_exception', {
      'message': error,
      'context': ?context,
      'fatal': false,
    });
  }

  Future<void> _logEvent(String name, Map<String, Object> parameters) async {
    _logToConsole(name, parameters);

    try {
      await _instance.logEvent(name: name, parameters: parameters);
    } on Object catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  void _logToConsole(String name, Map<String, dynamic> parameters) {
    if (kDebugMode) {
      final prettyJson = const JsonEncoder.withIndent('  ').convert(parameters);
      debugPrint('\n📊 Analytics Request: $name\n$prettyJson\n');
    }
  }
}

@Riverpod(keepAlive: true)
AnalyticsService analyticsService(Ref ref) {
  return FirebaseAnalyticsService();
}
