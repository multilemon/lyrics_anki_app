import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyrics_anki_app/app/app.dart';
import 'package:lyrics_anki_app/features/home/presentation/pages/home_page.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/repositories/i_lyrics_repository.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_stats.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockSrsRepository extends Mock implements SrsRepository {}

class MockLyricsRepository extends Mock implements ILyricsRepository {}

void main() {
  late SrsRepository srsRepository;
  late ILyricsRepository lyricsRepository;

  setUp(() {
    srsRepository = MockSrsRepository();
    lyricsRepository = MockLyricsRepository();

    when(() => srsRepository.getStats()).thenReturn(const SrsStats());
    when(() => srsRepository.watchCards()).thenAnswer(
      (_) => const Stream<List<SrsCard>>.empty(),
    );
    when(() => srsRepository.getDueCards()).thenReturn([]);

    when(() => lyricsRepository.isReady).thenReturn(true);
    when(() => lyricsRepository.getHistory()).thenReturn([]);
    when(() => lyricsRepository.watchHistory()).thenAnswer(
      (_) => const Stream<List<HistoryItem>>.empty(),
    );
  });

  group('App', () {
    testWidgets('renders HomePage', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            srsRepositoryProvider.overrideWithValue(srsRepository),
            lyricsRepositoryProvider.overrideWithValue(lyricsRepository),
          ],
          child: const App(),
        ),
      );
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
