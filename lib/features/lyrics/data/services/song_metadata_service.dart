import 'dart:convert';

import 'package:lyrics_anki_app/core/services/ai/ai_content_client.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/song_metadata.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'song_metadata_service.g.dart';

@Riverpod(keepAlive: true)
SongMetadataService songMetadataService(Ref ref) {
  return SongMetadataService(aiClient: ref.watch(aiContentClientProvider));
}

class SongMetadataService {
  SongMetadataService({
    AiContentClient aiClient = const FirebaseAiContentClient(),
  }) : _aiClient = aiClient;

  static const int _maxInputLength = 200;

  final AiContentClient _aiClient;

  static String _sanitizePromptField(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'[\x00-\x1F\x7F"]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.length <= _maxInputLength
        ? cleaned
        : cleaned.substring(0, _maxInputLength);
  }

  Future<SongMetadata> fetchMetadata({
    required String title,
    required String artist,
  }) async {
    final safeTitle = _sanitizePromptField(title);
    final safeArtist = _sanitizePromptField(artist);

    final prompt =
        'Identify the exact official song title and artist for '
        '"$safeTitle" by "$safeArtist", and find its official YouTube music '
        'video. Return JSON: {"title":"Exact Song Title (without any tags '
        'like MV, Official, Audio, brackets, etc.)", '
        '"artist":"Exact Artist Name", '
        '"youtube_url":"https://www.youtube.com/watch?v=ID"}. '
        'CRITICAL FOR ARTIST NAME: If the artist uses an English/Romaji '
        'stage name on international platforms (like Spotify/Apple Music), '
        'return THAT Romaji name instead of the Japanese script '
        '(e.g. return "Shimamo" instead of "しまも"). '
        'If no video is found, still return the cleaned title and artist '
        'with an empty youtube_url.';

    final text = await _aiClient.generateText(
      prompt: prompt,
      enableGoogleSearch: true,
    );

    if (text == null) {
      throw const FormatException('AI returned null metadata response');
    }

    final cleanJson = text
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final decoded = jsonDecode(cleanJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object for song metadata');
    }

    final youtubeUrl = decoded['youtube_url']?.toString() ?? '';
    final youtubeId = extractYoutubeId(youtubeUrl) ?? '';

    return SongMetadata(
      title: decoded['title']?.toString() ?? safeTitle,
      artist: decoded['artist']?.toString() ?? safeArtist,
      youtubeId: youtubeId,
    );
  }

  static final RegExp _youtubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');
  static const Set<String> _youtubeHosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
  };

  /// Extracts and validates an 11-character YouTube video ID from [url].
  static String? extractYoutubeId(String url) {
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }

    final host = uri.host.toLowerCase();
    String? candidate;
    if (_youtubeHosts.contains(host)) {
      candidate = uri.queryParameters['v'];
    } else if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
      candidate = uri.pathSegments.first;
    }

    if (candidate == null || !_youtubeIdPattern.hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }
}
