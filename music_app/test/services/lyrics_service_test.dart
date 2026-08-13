import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pro_music_player/services/lyrics_service.dart';

http.Response _trackListResponse(List<Map<String, dynamic>> tracks) =>
    _jsonResponse(jsonEncode({
      'message': {
        'body': {
          'track_list': tracks.map((t) => {'track': t}).toList(),
        },
      },
    }));

http.Response _jsonResponse(String body) => http.Response(
      body,
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('LyricsService.searchByLyrics', () {
    test('sends the snippet as an encoded q_lyrics query parameter', () async {
      Uri? requested;
      final service = LyricsService(
        client: MockClient((request) async {
          requested = request.url;
          return _trackListResponse([]);
        }),
      );

      await service.searchByLyrics('دلم گرفته');

      expect(requested, isNotNull);
      expect(requested!.host, 'api.musixmatch.com');
      expect(requested!.path, '/ws/1.1/track.search');
      expect(requested!.queryParameters['q_lyrics'], 'دلم گرفته');
      expect(requested!.queryParameters['f_has_lyrics'], '1');
      expect(requested!.queryParameters['page_size'], '10');
      expect(requested!.queryParameters['apikey'], isNotEmpty);
    });

    test('maps tracks to songs, prefixing ids and keeping the snippet',
        () async {
      final service = LyricsService(
        client: MockClient((_) async => _trackListResponse([
              {
                'track_id': 55,
                'track_name': 'عنوان',
                'artist_name': 'خواننده',
                'album_name': 'آلبوم',
                'album_coverart_500x500': 'https://example.com/500.jpg',
                'album_coverart_350x350': 'https://example.com/350.jpg',
              },
            ])),
      );

      final songs = await service.searchByLyrics('شعر');

      expect(songs, hasLength(1));
      expect(songs.single.id, 'mxm_55');
      expect(songs.single.title, 'عنوان');
      expect(songs.single.artist, 'خواننده');
      expect(songs.single.album, 'آلبوم');
      expect(songs.single.coverUrl, 'https://example.com/500.jpg');
      expect(songs.single.lyricsSnippet, 'شعر');
    });

    test('falls back to the 350x350 cover art when the larger one is absent',
        () async {
      final service = LyricsService(
        client: MockClient((_) async => _trackListResponse([
              {
                'track_id': 1,
                'track_name': 't',
                'artist_name': 'a',
                'album_coverart_350x350': 'https://example.com/350.jpg',
              },
            ])),
      );

      final songs = await service.searchByLyrics('شعر');

      expect(songs.single.coverUrl, 'https://example.com/350.jpg');
    });

    test('defaults missing titles and artists to an empty string', () async {
      final service = LyricsService(
        client: MockClient((_) async => _trackListResponse([
              {'track_id': 2},
            ])),
      );

      final songs = await service.searchByLyrics('شعر');

      expect(songs.single.title, isEmpty);
      expect(songs.single.artist, isEmpty);
      expect(songs.single.album, isNull);
      expect(songs.single.coverUrl, isNull);
    });

    test('returns an empty list when the response has no track list', () async {
      final service = LyricsService(
        client: MockClient((_) async => _jsonResponse('{"message":{}}')),
      );

      expect(await service.searchByLyrics('شعر'), isEmpty);
    });

    test('throws when the API responds with a non-200 status', () async {
      final service = LyricsService(
        client: MockClient((_) async => http.Response('nope', 503)),
      );

      expect(service.searchByLyrics('شعر'), throwsException);
    });
  });
}
