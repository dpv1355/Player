import '../utils/api_client.dart';

/// جستجوی موزیک ویدیوی رسمی یک آهنگ از طریق YouTube Data API (رسمی و قانونی).
/// API Key را از Google Cloud Console (فعال‌سازی YouTube Data API v3) بگیرید.
class YoutubeService {
  static const String _apiKey = 'YOUR_YOUTUBE_DATA_API_KEY';
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3/search';

  /// خروجی: videoId یوتیوب برای پخش (یا null اگر چیزی پیدا نشد)
  Future<String?> findMusicVideoId({
    required String title,
    required String artist,
  }) async {
    final data = await ApiClient.getJson(ApiClient.buildUri(_baseUrl, {
      'part': 'snippet',
      'maxResults': '1',
      'type': 'video',
      'videoCategoryId': '10', // دسته موسیقی
      'q': '$artist $title official music video',
      'key': _apiKey,
    }));
    if (data == null) return null;

    final items = data['items'] as List? ?? [];
    if (items.isEmpty) return null;

    return items.first['id']?['videoId'];
  }
}
