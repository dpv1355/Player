import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pro_music_player/services/youtube_service.dart';

void main() {
  group('YoutubeService.findMusicVideoId', () {
    test('queries the music category for the official video of the song',
        () async {
      Uri? requested;
      final service = YoutubeService(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(jsonEncode({'items': []}), 200);
        }),
      );

      await service.findMusicVideoId(title: 'عنوان', artist: 'خواننده');

      expect(requested, isNotNull);
      expect(requested!.host, 'www.googleapis.com');
      expect(requested!.path, '/youtube/v3/search');
      expect(requested!.queryParameters['type'], 'video');
      expect(requested!.queryParameters['maxResults'], '1');
      expect(requested!.queryParameters['videoCategoryId'], '10');
      expect(
        requested!.queryParameters['q'],
        'خواننده عنوان official music video',
      );
      expect(requested!.queryParameters['key'], isNotEmpty);
    });

    test('returns the video id of the first result', () async {
      final service = YoutubeService(
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'items': [
                  {'id': {'videoId': 'first'}},
                  {'id': {'videoId': 'second'}},
                ],
              }),
              200,
            )),
      );

      expect(
        await service.findMusicVideoId(title: 't', artist: 'a'),
        'first',
      );
    });

    test('returns null when the API returns no items', () async {
      final service = YoutubeService(
        client: MockClient((_) async => http.Response('{"items":[]}', 200)),
      );

      expect(await service.findMusicVideoId(title: 't', artist: 'a'), isNull);
    });

    test('returns null when the response has no items field', () async {
      final service = YoutubeService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      expect(await service.findMusicVideoId(title: 't', artist: 'a'), isNull);
    });

    test('returns null when the first result carries no video id', () async {
      final service = YoutubeService(
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'items': [
                  {'id': {'kind': 'youtube#channel'}},
                ],
              }),
              200,
            )),
      );

      expect(await service.findMusicVideoId(title: 't', artist: 'a'), isNull);
    });

    test('returns null on a non-200 status instead of throwing', () async {
      final service = YoutubeService(
        client: MockClient((_) async => http.Response('quota exceeded', 403)),
      );

      expect(await service.findMusicVideoId(title: 't', artist: 'a'), isNull);
    });
  });
}
