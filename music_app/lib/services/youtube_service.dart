import 'dart:convert';
import 'package:http/http.dart' as http;

/// جستجوی موزیک ویدیوی رسمی یک آهنگ از طریق YouTube Data API (رسمی و قانونی).
///
/// کلید API در زمان بیلد تزریق می‌شود:
/// `flutter run --dart-define=YOUTUBE_API_KEY=...`
class YoutubeService {
  static const String _apiKey = String.fromEnvironment('YOUTUBE_API_KEY');
  static const String _host = 'www.googleapis.com';
  static const String _path = '/youtube/v3/search';

  static final RegExp _videoIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static bool get isConfigured => _apiKey.isNotEmpty;

  /// خروجی: videoId یوتیوب برای پخش (یا null اگر چیزی پیدا نشد)
  Future<String?> findMusicVideoId({
    required String title,
    required String artist,
  }) async {
    if (!isConfigured) return null;

    final query = '$artist $title official music video'.trim();
    if (query.isEmpty) return null;

    final uri = Uri.https(_host, _path, {
      'part': 'snippet',
      'maxResults': '1',
      'type': 'video',
      'videoCategoryId': '10', // دسته موسیقی
      'q': query,
      'key': _apiKey,
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    if (data is! Map) return null;
    final items = data['items'] as List? ?? [];
    if (items.isEmpty) return null;

    final first = items.first;
    final id = first is Map && first['id'] is Map ? first['id']['videoId'] : null;
    if (id is! String || !_videoIdPattern.hasMatch(id)) return null;
    return id;
  }
}
