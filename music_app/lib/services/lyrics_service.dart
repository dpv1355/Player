import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song.dart';

/// سرویس تشخیص آهنگ از روی بخشی از شعر (فارسی یا خارجی)
/// از طریق API رسمی Musixmatch. برای استفاده باید یک API Key
/// معتبر از https://developer.musixmatch.com بگیرید و در پایین جایگزین کنید.
class LyricsService {
  static const String _apiKey = 'YOUR_MUSIXMATCH_API_KEY';
  static const String _baseUrl = 'https://api.musixmatch.com/ws/1.1';

  final http.Client _client;

  LyricsService({http.Client? client}) : _client = client ?? http.Client();

  /// جستجوی آهنگ بر اساس بخشی از متن/شعر
  Future<List<Song>> searchByLyrics(String lyricsSnippet) async {
    final uri = Uri.parse(
      '$_baseUrl/track.search'
      '?q_lyrics=${Uri.encodeComponent(lyricsSnippet)}'
      '&f_has_lyrics=1'
      '&s_track_rating=desc'
      '&page_size=10'
      '&apikey=$_apiKey',
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('خطا در ارتباط با سرویس تشخیص آهنگ');
    }

    final data = jsonDecode(response.body);
    final trackList = data['message']?['body']?['track_list'] as List? ?? [];

    return trackList.map<Song>((item) {
      final track = item['track'];
      return Song(
        id: 'mxm_${track['track_id']}',
        title: track['track_name'] ?? '',
        artist: track['artist_name'] ?? '',
        album: track['album_name'],
        coverUrl: track['album_coverart_500x500'] ??
            track['album_coverart_350x350'],
        lyricsSnippet: lyricsSnippet,
      );
    }).toList();
  }
}
