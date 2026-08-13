import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pro_music_player/services/youtube_service.dart';
import 'package:pro_music_player/utils/app_exception.dart';

void main() {
  test('کلید نامعتبر (۴۰۳) به ApiException تبدیل می‌شود و null برنمی‌گردد', () {
    final service = YoutubeService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('{}', 403)),
    );

    expect(
      service.findMusicVideoId(title: 'آهنگ', artist: 'خواننده'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403)),
    );
  });

  test('لیست خالی نتایج یعنی «پیدا نشد» و null برمی‌گردد', () async {
    final service = YoutubeService(
      apiKey: 'test-key',
      client: MockClient(
        (_) async => http.Response(jsonEncode({'items': []}), 200),
      ),
    );

    expect(
      await service.findMusicVideoId(title: 'آهنگ', artist: 'خواننده'),
      isNull,
    );
  });

  test('پاسخ بدون فیلد items به ApiException تبدیل می‌شود', () {
    final service = YoutubeService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('{"foo":1}', 200)),
    );

    expect(
      service.findMusicVideoId(title: 'آهنگ', artist: 'خواننده'),
      throwsA(isA<ApiException>()),
    );
  });

  test('videoId معتبر برگردانده می‌شود', () async {
    final service = YoutubeService(
      apiKey: 'test-key',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'items': [
              {'id': {'videoId': 'abc123'}}
            ]
          }),
          200,
        ),
      ),
    );

    expect(
      await service.findMusicVideoId(title: 'آهنگ', artist: 'خواننده'),
      'abc123',
    );
  });
}
