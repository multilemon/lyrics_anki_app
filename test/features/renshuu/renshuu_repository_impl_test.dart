import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/data/repositories/renshuu_repository_impl.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';

void main() {
  http.Response jsonResponse(Map<String, dynamic> data, [int status = 200]) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(data)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  group('RenshuuRepositoryImpl', () {
    test('verifyApiKey parses profile and api_usage', () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.path, '/v1/profile');
        expect(request.headers['Authorization'], 'Bearer test-key');
        return http.Response(
          jsonEncode({
            'id': 42,
            'real_name': 'Hana',
            'adventure_level': 12,
            'api_usage': {
              'calls_today': 5,
              'daily_allowance': 500,
            },
          }),
          200,
        );
      });

      final repo = RenshuuRepositoryImpl(
        RenshuuApiClient(client: mockHttp),
      );

      final profile = await repo.verifyApiKey('test-key');
      expect(profile.id, 42);
      expect(profile.realName, 'Hana');
      expect(profile.adventureLevel, 12);
      expect(profile.apiUsage?.callsToday, 5);
      expect(profile.apiUsage?.dailyAllowance, 500);
    });

    test('verifyApiKey throws auth RenshuuApiException on 401', () async {
      final mockHttp = MockClient((request) async {
        return http.Response('{"error":"Unauthorized"}', 401);
      });

      final repo = RenshuuRepositoryImpl(
        RenshuuApiClient(client: mockHttp),
      );

      await expectLater(
        repo.verifyApiKey('bad-key'),
        throwsA(
          isA<RenshuuApiException>().having(
            (e) => e.isAuthError,
            'isAuthError',
            isTrue,
          ),
        ),
      );
    });

    test('fetchDestinations filters schedules and lists by termType', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/v1/schedule') {
          return http.Response(
            jsonEncode({
              'schedules': [
                {
                  'id': 101,
                  'name': 'Song Vocab',
                  'booktype': 'vocab',
                  'is_frozen': 0,
                  'terms': {'total_count': 25},
                },
                {
                  'id': 102,
                  'name': 'Kanji Deck',
                  'booktype': 'kanji',
                  'is_frozen': 0,
                  'terms': {'total_count': 10},
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/v1/lists') {
          return http.Response(
            jsonEncode({
              'termtype_groups': [
                {
                  'termtype': 'vocab',
                  'groups': [
                    {
                      'group_title': 'My Lists',
                      'lists': [
                        {
                          'list_id': 201,
                          'title': 'J-Pop Words',
                          'num_terms': 12,
                        },
                      ],
                    },
                  ],
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = RenshuuRepositoryImpl(
        RenshuuApiClient(client: mockHttp),
      );

      final allDestinations = await repo.fetchAllDestinations(apiKey: 'key');
      final vocabDestinations = allDestinations[RenshuuTermType.vocab] ?? [];
      expect(vocabDestinations, hasLength(2));
      expect(vocabDestinations[0].kind, RenshuuDestinationKind.schedule);
      expect(vocabDestinations[0].name, 'Song Vocab');
      expect(vocabDestinations[1].kind, RenshuuDestinationKind.list);
      expect(vocabDestinations[1].name, 'J-Pop Words');
    });

    test(
      'syncVocabs matches reading, skips already present, and tracks unmatched',
      () async {
        final addedWordIds = <String>[];
        final mockHttp = MockClient((request) async {
          if (request.url.path == '/v1/word/search') {
            final q = request.url.queryParameters['value'];
            if (q == '橋') {
              return jsonResponse({
                'words': [
                  {
                    'id': 10,
                    'kanji_full': '橋',
                    'hiragana_full': 'きょう',
                    'is_common': false,
                  },
                  {
                    'id': 11,
                    'kanji_full': '橋',
                    'hiragana_full': 'はし',
                    'is_common': true,
                    'presence': {
                      'scheds': [
                        {'sched_id': 500, 'hasWord': 0},
                      ],
                    },
                  },
                ],
                'api_usage': {'calls_today': 10, 'daily_allowance': 500},
              });
            }
            if (q == '桜') {
              return jsonResponse({
                'words': [
                  {
                    'id': 22,
                    'kanji_full': '桜',
                    'hiragana_full': 'さくら',
                    'is_common': true,
                    'presence': {
                      'scheds': [
                        {'sched_id': 500, 'hasWord': 1},
                      ],
                    },
                  },
                ],
              });
            }
            return jsonResponse({'words': <dynamic>[]});
          }

          if (request.method == 'PUT' &&
              request.url.path.startsWith('/v1/word/')) {
            final id = request.url.path.split('/').last;
            expect(request.url.queryParameters['sched_id'], '500');
            addedWordIds.add(id);
            return http.Response(
              jsonEncode({
                'api_usage': {'calls_today': 11, 'daily_allowance': 500},
              }),
              200,
            );
          }

          return http.Response('{}', 404);
        });

        final repo = RenshuuRepositoryImpl(
          RenshuuApiClient(client: mockHttp),
        );

        const dest = RenshuuDestination(
          id: '500',
          name: 'Test Schedule',
          termType: RenshuuTermType.vocab,
          kind: RenshuuDestinationKind.schedule,
        );

        final result = await repo.syncVocabs(
          apiKey: 'key',
          destination: dest,
          vocabs: [
            Vocab(
              word: '橋',
              reading: 'はし',
              meaning: 'bridge',
              jlptV: 'N5',
              jlptK: 'N4',
              context: '',
              partOfSpeech: 'Noun',
              nuanceNote: '',
            ),
            Vocab(
              word: '桜',
              reading: 'サクラ',
              meaning: 'cherry blossom',
              jlptV: 'N5',
              jlptK: 'N3',
              context: '',
              partOfSpeech: 'Noun',
              nuanceNote: '',
            ),
            Vocab(
              word: '存在しない造語',
              reading: '',
              meaning: 'none',
              jlptV: 'N1',
              jlptK: 'N1',
              context: '',
              partOfSpeech: 'Noun',
              nuanceNote: '',
            ),
          ],
        );

        expect(addedWordIds, ['11']);
        expect(result.addedCount, 1);
        expect(result.skippedCount, 1);
        expect(result.unmatchedItems, ['存在しない造語']);
        expect(result.failedItems, isEmpty);
        expect(result.apiUsage?.callsToday, 11);
      },
    );

    test('syncKanji calls PUT /v1/kanji/{char} directly', () async {
      final putPaths = <String>[];
      final mockHttp = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.queryParameters['list_id'], '77');
        putPaths.add(Uri.decodeComponent(request.url.path));
        return http.Response(
          jsonEncode({
            'api_usage': {'calls_today': 12, 'daily_allowance': 500},
          }),
          200,
        );
      });

      final repo = RenshuuRepositoryImpl(
        RenshuuApiClient(client: mockHttp),
      );

      const dest = RenshuuDestination(
        id: '77',
        name: 'Kanji List',
        termType: RenshuuTermType.kanji,
        kind: RenshuuDestinationKind.list,
      );

      final result = await repo.syncKanji(
        apiKey: 'key',
        destination: dest,
        kanjiList: [
          Kanji(char: '桜', level: 'N3', meanings: 'cherry', readings: 'オウ|さくら'),
          Kanji(char: '花', level: 'N5', meanings: 'flower', readings: 'カ|はな'),
        ],
      );

      expect(putPaths, ['/v1/kanji/桜', '/v1/kanji/花']);
      expect(result.addedCount, 2);
      expect(result.failedItems, isEmpty);
    });

    test(
      'syncGrammar cleans grammar notation, skips present, and adds match',
      () async {
        final addedGrammarIds = <String>[];
        final mockHttp = MockClient((request) async {
          if (request.url.path == '/v1/grammar/search') {
            final q = request.url.queryParameters['value'];
            if (q == 'てみる') {
              return jsonResponse({
                'grammar': [
                  {
                    'id': 88,
                    'title_japanese': 'てみる',
                    'presence': {
                      'scheds': [
                        {'sched_id': 900, 'hasWord': 0},
                      ],
                    },
                  },
                ],
              });
            }
            if (q == 'ながら') {
              return jsonResponse({
                'grammar': [
                  {
                    'id': 6,
                    'title_japanese': 'ながら',
                    'presence': {
                      'scheds': [
                        {'sched_id': 900, 'hasWord': 1},
                      ],
                    },
                  },
                ],
              });
            }
            return jsonResponse({'grammar': <dynamic>[]});
          }

          if (request.method == 'PUT' &&
              request.url.path.startsWith('/v1/grammar/')) {
            expect(request.url.queryParameters['sched_id'], '900');
            addedGrammarIds.add(request.url.path.split('/').last);
            return jsonResponse({
              'api_usage': {'calls_today': 20, 'daily_allowance': 500},
            });
          }

          return http.Response('{}', 404);
        });

        final repo = RenshuuRepositoryImpl(
          RenshuuApiClient(client: mockHttp),
        );

        const dest = RenshuuDestination(
          id: '900',
          name: 'Grammar Schedule',
          termType: RenshuuTermType.grammar,
          kind: RenshuuDestinationKind.schedule,
        );

        final result = await repo.syncGrammar(
          apiKey: 'key',
          destination: dest,
          grammarList: [
            Grammar(
              point: 'V.てみる',
              level: 'N4',
              explanation: 'try doing',
              usage: '食べてみる',
            ),
            Grammar(
              point: '〜ながら',
              level: 'N4',
              explanation: 'while doing',
              usage: '歩きながら',
            ),
          ],
        );

        expect(addedGrammarIds, ['88']);
        expect(result.addedCount, 1);
        expect(result.skippedCount, 1);
        expect(result.unmatchedItems, isEmpty);
        expect(result.failedItems, isEmpty);
      },
    );
  });
}
