import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pro_music_player/services/lyrics_service.dart';
import 'package:pro_music_player/utils/app_exception.dart';

void main() {
  // بدون این هدر، http.Response متن فارسی را با latin1 کد می‌کند.
  const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

  String bodyWith({int status = 200, List<Map<String, dynamic>> tracks = const []}) =>
      jsonEncode({
        'message': {
          'header': {'status_code': status},
          'body': {'track_list': tracks},
        },
      });

  test('کلید API تنظیم‌نشده به ConfigurationException تبدیل می‌شود', () {
    final service = LyricsService(
      client: MockClient((_) async => http.Response(bodyWith(), 200)),
    );

    expect(service.isConfigured, isFalse);
    expect(
      service.searchByLyrics('یک متن'),
      throwsA(isA<ConfigurationException>()),
    );
  });

  test('خطای داخل بدنه پاسخ (کد HTTP 200) به ApiException تبدیل می‌شود', () {
    final service = LyricsService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(bodyWith(status: 401), 200)),
    );

    expect(
      service.searchByLyrics('یک متن'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
    );
  });

  test('پاسخ غیر ۲۰۰ به ApiException تبدیل می‌شود', () {
    final service = LyricsService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('boom', 503)),
    );

    expect(
      service.searchByLyrics('یک متن'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 503)),
    );
  });

  test('پاسخ نامعتبر JSON به ApiException تبدیل می‌شود', () {
    final service = LyricsService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('<html>', 200)),
    );

    expect(service.searchByLyrics('یک متن'), throwsA(isA<ApiException>()));
  });

  test('قطع بودن شبکه به NetworkException تبدیل می‌شود', () {
    final service = LyricsService(
      apiKey: 'test-key',
      client: MockClient((_) async => throw http.ClientException('failed')),
    );

    expect(service.searchByLyrics('یک متن'), throwsA(isA<NetworkException>()));
  });

  test('رکورد ناقص فقط نادیده گرفته می‌شود و بقیه نتایج برمی‌گردند', () async {
    final service = LyricsService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
            bodyWith(tracks: [
              {'track': {'track_id': 1, 'artist_name': 'خواننده'}}, // بدون عنوان
              {
                'track': {
                  'track_id': 2,
                  'track_name': 'آهنگ',
                  'artist_name': 'خواننده',
                }
              },
            ]),
            200,
            headers: jsonHeaders,
          )),
    );

    final results = await service.searchByLyrics('یک متن');

    expect(results, hasLength(1));
    expect(results.single.id, 'mxm_2');
  });
}
