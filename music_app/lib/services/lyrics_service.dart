import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../utils/safe_url.dart';

/// سرویس تشخیص آهنگ از روی بخشی از شعر (فارسی یا خارجی)
/// از طریق API رسمی Musixmatch.
///
/// کلید API هرگز داخل کد قرار نمی‌گیرد؛ در زمان بیلد تزریق می‌شود:
/// `flutter run --dart-define=MUSIXMATCH_API_KEY=...`
class LyricsService {
  static const String _apiKey = String.fromEnvironment('MUSIXMATCH_API_KEY');
  static const String _host = 'api.musixmatch.com';
  static const String _basePath = '/ws/1.1';

  /// بیشترین طول متن ورودی که به سرویس بیرونی فرستاده می‌شود.
  static const int maxSnippetLength = 500;

  static bool get isConfigured => _apiKey.isNotEmpty;

  /// جستجوی آهنگ بر اساس بخشی از متن/شعر
  Future<List<Song>> searchByLyrics(String lyricsSnippet) async {
    if (!isConfigured) {
      throw StateError(
        'کلید Musixmatch تنظیم نشده است. برنامه را با '
        '--dart-define=MUSIXMATCH_API_KEY=... بیلد کنید.',
      );
    }

    final snippet = lyricsSnippet.trim();
    if (snippet.isEmpty) return [];
    final query = snippet.length > maxSnippetLength
        ? snippet.substring(0, maxSnippetLength)
        : snippet;

    final uri = Uri.https(_host, '$_basePath/track.search', {
      'q_lyrics': query,
      'f_has_lyrics': '1',
      's_track_rating': 'desc',
      'page_size': '10',
      'apikey': _apiKey,
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('خطا در ارتباط با سرویس تشخیص آهنگ');
    }

    final data = jsonDecode(response.body);
    if (data is! Map) throw Exception('پاسخ نامعتبر از سرویس تشخیص آهنگ');
    final body = data['message'] is Map ? data['message']['body'] : null;
    final trackList = (body is Map ? body['track_list'] : null) as List? ?? [];

    return trackList
        .whereType<Map>()
        .map((item) => item['track'])
        .whereType<Map>()
        .map<Song>((track) {
      return Song(
        id: 'mxm_${track['track_id']}',
        title: track['track_name']?.toString() ?? '',
        artist: track['artist_name']?.toString() ?? '',
        album: track['album_name']?.toString(),
        coverUrl: safeHttpsUrl(track['album_coverart_500x500']?.toString()) ??
            safeHttpsUrl(track['album_coverart_350x350']?.toString()),
        lyricsSnippet: query,
      );
    }).toList();
  }
}
