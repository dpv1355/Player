import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/app_exception.dart';

/// جستجوی موزیک ویدیوی رسمی یک آهنگ از طریق YouTube Data API (رسمی و قانونی).
/// API Key را از Google Cloud Console (فعال‌سازی YouTube Data API v3) بگیرید.
class YoutubeService {
  /// مقدار جایگزین‌شدنی: کلید واقعی YouTube Data API را اینجا بگذارید.
  static const String defaultApiKey = 'YOUR_YOUTUBE_DATA_API_KEY';
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3/search';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  final String _apiKey;

  YoutubeService({http.Client? client, String apiKey = defaultApiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey;

  bool get isConfigured => _apiKey != defaultApiKey && _apiKey.isNotEmpty;

  /// خروجی: videoId یوتیوب برای پخش، یا null فقط وقتی که واقعاً ویدیویی
  /// پیدا نشد. خطاهای شبکه/تنظیمات/سرویس پرتاب می‌شوند تا با «پیدا نشد»
  /// اشتباه گرفته نشوند.
  Future<String?> findMusicVideoId({
    required String title,
    required String artist,
  }) async {
    if (!isConfigured) {
      throw const ConfigurationException(
        'کلید YouTube Data API تنظیم نشده است. مقدار _apiKey را در '
        'lib/services/youtube_service.dart جایگزین کنید.',
      );
    }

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

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException catch (e, st) {
      throw NetworkException(
        'زمان پاسخ یوتیوب به پایان رسید.',
        cause: e,
        causeStackTrace: st,
      );
    } on SocketException catch (e, st) {
      throw NetworkException(
        'اتصال به اینترنت برقرار نیست.',
        cause: e,
        causeStackTrace: st,
      );
    } on http.ClientException catch (e, st) {
      throw NetworkException(
        'ارتباط با یوتیوب قطع شد.',
        cause: e,
        causeStackTrace: st,
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        _messageForStatus(response.statusCode),
        statusCode: response.statusCode,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (e, st) {
      throw ApiException(
        'پاسخ یوتیوب قابل خواندن نبود.',
        statusCode: response.statusCode,
        cause: e,
        causeStackTrace: st,
      );
    }

    final items = decoded is Map ? decoded['items'] : null;
    if (items is! List) {
      throw ApiException(
        'پاسخ یوتیوب قابل خواندن نبود.',
        statusCode: response.statusCode,
        cause: FormatException('items نامعتبر: $items'),
      );
    }
    if (items.isEmpty) return null;

    final first = items.first;
    final id = first is Map ? first['id'] : null;
    final videoId = id is Map ? id['videoId'] : null;
    return videoId is String && videoId.isNotEmpty ? videoId : null;
  }

  String _messageForStatus(int status) {
    switch (status) {
      case 400:
      case 401:
      case 403:
        return 'کلید YouTube Data API معتبر نیست یا سهمیه آن تمام شده است.';
      case 429:
        return 'تعداد درخواست‌ها به یوتیوب بیش از حد مجاز است.';
      default:
        return 'یوتیوب پاسخ نداد (کد $status).';
    }
  }
}
