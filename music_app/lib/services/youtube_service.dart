import 'dart:convert';
import 'package:http/http.dart' as http;

/// جستجوی موزیک ویدیوی رسمی یک آهنگ از طریق YouTube Data API (رسمی و قانونی).
/// API Key را از Google Cloud Console (فعال‌سازی YouTube Data API v3) بگیرید.
class YoutubeService {
  static const String _apiKey = 'YOUR_YOUTUBE_DATA_API_KEY';
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3/search';

  final http.Client _client;

  YoutubeService({http.Client? client}) : _client = client ?? http.Client();

  /// خروجی: videoId یوتیوب برای پخش (یا null اگر چیزی پیدا نشد)
  Future<String?> findMusicVideoId({
    required String title,
    required String artist,
  }) async {
    final query = '$artist $title official music video';
    final uri = Uri.parse(
      '$_baseUrl'
      '?part=snippet'
      '&maxResults=1'
      '&type=video'
      '&videoCategoryId=10' // دسته موسیقی
      '&q=${Uri.encodeComponent(query)}'
      '&key=$_apiKey',
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    final items = data['items'] as List? ?? [];
    if (items.isEmpty) return null;

    return items.first['id']?['videoId'];
  }
}
