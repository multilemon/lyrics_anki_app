import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lyrics_anki_app/features/anki/domain/services/anki_card_formatter.dart';
import 'package:lyrics_anki_app/features/lyrics/data/services/song_metadata_service.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/presentation/providers/renshuu_settings_notifier.dart';

void main() {
  group('RenshuuSettingsState redaction', () {
    test('toString masks connected apiKey', () {
      const state = RenshuuSettingsState(
        apiKey: 'super-secret-renshuu-token',
        profileName: 'Alice',
      );

      final text = state.toString();
      expect(text, isNot(contains('super-secret-renshuu-token')));
      expect(text, contains('[REDACTED]'));
      expect(text, contains('Alice'));
    });

    test('toString shows null when disconnected', () {
      const state = RenshuuSettingsState();
      expect(state.toString(), contains('apiKey: null'));
    });
  });

  group('AnkiCardFormatter sanitization', () {
    const formatter = AnkiCardFormatter();

    test('HTML-escapes malicious markup in vocab, grammar, and kanji', () {
      final notes = formatter.formatNotes(
        vocabs: [
          Vocab(
            word: '<script>alert(1)</script>',
            reading: 'a&b',
            meaning: '<img src=x onerror="steal()">',
            context: 'line1\nline2',
            jlptV: 'N3\tbad',
            jlptK: 'N3',
            partOfSpeech: 'Noun',
            nuanceNote: "it's <b>bold</b>",
          ),
        ],
        grammar: [
          Grammar(
            point: '<svg onload=alert(1)>',
            explanation: 'A & B',
            usage: '"quoted"',
            level: 'N2',
          ),
        ],
        kanji: [
          Kanji(
            char: '<a>',
            meanings: 'test<script>',
            readings: 'a\nb',
            level: 'N1',
          ),
        ],
      );

      expect(notes, hasLength(3));

      // Vocab
      expect(notes[0].front, isNot(contains('<script>')));
      expect(notes[0].front, contains('&lt;script&gt;'));
      expect(notes[0].back, isNot(contains('<img')));
      expect(notes[0].back, contains('&lt;img'));
      expect(notes[0].back, contains('line1<br>line2'));
      expect(notes[0].tags, contains('N3_bad'));

      // Grammar
      expect(notes[1].front, isNot(contains('<svg')));
      expect(notes[1].back, contains('A &amp; B'));
      expect(notes[1].back, contains('&quot;quoted&quot;'));

      // Kanji
      expect(notes[2].front, contains('&lt;a&gt;'));
      expect(notes[2].back, isNot(contains('<script>')));
    });

    test('strips newlines and tabs from deckName to prevent TSV header '
        'injection', () {
      final deckName = formatter.buildDeckName(
        songTitle: 'Song\n#html:false',
        artist: 'Artist\r\nInjected\tTab',
        userLevel: 'N3\nBad',
        includeLevelPrefix: true,
      );

      expect(deckName, isNot(contains('\n')));
      expect(deckName, isNot(contains('\r')));
      expect(deckName, isNot(contains('\t')));
    });
  });

  group('SongMetadataService.extractYoutubeId', () {
    test('accepts valid youtube.com and youtu.be URLs', () {
      expect(
        SongMetadataService.extractYoutubeId(
          'https://www.youtube.com/watch?v=SX_ViT4Ra7k',
        ),
        'SX_ViT4Ra7k',
      );
      expect(
        SongMetadataService.extractYoutubeId('https://youtu.be/SX_ViT4Ra7k'),
        'SX_ViT4Ra7k',
      );
    });

    test('rejects spoofed hosts, non-http schemes, and invalid IDs', () {
      expect(
        SongMetadataService.extractYoutubeId(
          'https://evil-youtube.com/watch?v=SX_ViT4Ra7k',
        ),
        isNull,
      );
      expect(
        SongMetadataService.extractYoutubeId(
          'javascript:alert(1)//youtube.com?v=SX_ViT4Ra7k',
        ),
        isNull,
      );
      expect(
        SongMetadataService.extractYoutubeId(
          'https://www.youtube.com/watch?v=../../admin',
        ),
        isNull,
      );
      expect(
        SongMetadataService.extractYoutubeId(
          'https://www.youtube.com/watch?v=short',
        ),
        isNull,
      );
    });
  });

  group('RenshuuApiClient path encoding', () {
    test('URL-encodes wordId and grammarId path segments', () async {
      final requestedPaths = <String>[];
      final mockClient = MockClient((request) async {
        requestedPaths.add(request.url.path);
        return http.Response('{}', 200);
      });
      final api = RenshuuApiClient(client: mockClient);
      const dest = RenshuuDestination(
        id: '123',
        name: 'Test',
        kind: RenshuuDestinationKind.schedule,
        termType: RenshuuTermType.vocab,
      );

      await api.addWordToDestination(
        'key',
        wordId: '../profile',
        destination: dest,
      );
      await api.addGrammarToDestination(
        'key',
        grammarId: '1/2?x=3',
        destination: dest,
      );

      expect(requestedPaths[0], '/v1/word/..%2Fprofile');
      expect(requestedPaths[1], '/v1/grammar/1%2F2%3Fx%3D3');
    });
  });
}
