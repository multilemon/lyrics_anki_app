import 'package:go_router/go_router.dart';
import 'package:lyrics_anki_app/features/home/presentation/pages/home_page.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/pages/lyrics_page.dart';
import 'package:lyrics_anki_app/features/settings/presentation/pages/language_selection_page.dart';
import 'package:lyrics_anki_app/features/srs/presentation/pages/srs_review_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

String? _clampQueryParam(String? value, int maxLength) {
  if (value == null) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed.length <= maxLength
      ? trimmed
      : trimmed.substring(0, maxLength);
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: 'lyrics',
            name: 'lyrics',
            builder: (context, state) {
              final title = _clampQueryParam(
                state.uri.queryParameters['title'],
                200,
              );
              final artist = _clampQueryParam(
                state.uri.queryParameters['artist'],
                200,
              );
              final language = _clampQueryParam(
                state.uri.queryParameters['language'],
                50,
              );
              return LyricsPage(
                title: title,
                artist: artist,
                language: language,
              );
            },
          ),
          GoRoute(
            path: 'review',
            name: 'review',
            builder: (context, state) => const SrsReviewPage(),
          ),
          GoRoute(
            path: 'language',
            name: 'language',
            builder: (context, state) => const LanguageSelectionPage(),
          ),
        ],
      ),
    ],
  );
}
