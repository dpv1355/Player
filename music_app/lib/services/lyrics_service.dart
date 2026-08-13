import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../utils/app_exception.dart';

/// سرویس تشخیص آهنگ از روی بخشی از شعر (فارسی یا خارجی)
/// از طریق API رسمی Musixmatch. برای استفاده باید یک API Key
/// معتبر از https://developer.musixmatch.com بگیرید و در پایین جایگزین کنید.
class LyricsService {
  /// مقدار جایگزین‌شدنی: کلید واقعی Musixmatch را اینجا بگذارید.
  static const String defaultApiKey = 'YOUR_MUSIXMATCH_API_KEY';
  static const String _baseUrl = 'https://api.musixmatch.com/ws/1.1';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  final String _apiKey;

  LyricsService({http.Client? client, String apiKey = defaultApiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey;

  bool get isConfigured => _apiKey != defaultApiKey && _apiKey.isNotEmpty;

  /// جستجوی آهنگ بر اساس بخشی از متن/شعر.
  ///
  /// در صورت بروز مشکل، یکی از [ConfigurationException]، [NetworkException]
  /// یا [ApiException] پرتاب می‌شود تا لایه UI بتواند پیام دقیق نشان دهد.
  Future<List<Song>> searchByLyrics(String lyricsSnippet) async {
    if (!isConfigured) {
      throw const ConfigurationException(
        'کلید API سرویس شعر تنظیم نشده است. مقدار _apiKey را در '
        'lib/services/lyrics_service.dart جایگزین کنید.',
      );
    }

    final uri = Uri.parse(
      '$_baseUrl/track.search'
      '?q_lyrics=${Uri.encodeComponent(lyricsSnippet)}'
      '&f_has_lyrics=1'
      '&s_track_rating=desc'
      '&page_size=10'
      '&apikey=$_apiKey',
    );

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException catch (e, st) {
      throw NetworkException(
        'زمان پاسخ سرویس تشخیص آهنگ به پایان رسید. دوباره تلاش کنید.',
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
        'ارتباط با سرویس تشخیص آهنگ قطع شد.',
        cause: e,
        causeStackTrace: st,
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        'سرویس تشخیص آهنگ پاسخ نداد (کد ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    final Map<String, dynamic> body = _decodeBody(response.body);

    // Musixmatch خطاها را با کد 200 و داخل header.status_code برمی‌گرداند،
    // پس بررسی statusCode به‌تنهایی کافی نیست.
    final header = body['message']?['header'];
    final apiStatus = (header is Map ? header['status_code'] : null) as int?;
    if (apiStatus != null && apiStatus != 200) {
      throw ApiException(
        _messageForApiStatus(apiStatus),
        statusCode: apiStatus,
      );
    }

    final trackList = body['message']?['body']?['track_list'];
    if (trackList is! List) {
      throw ApiException(
        'پاسخ سرویس تشخیص آهنگ قابل خواندن نبود.',
        statusCode: response.statusCode,
        cause: FormatException('track_list نامعتبر: $trackList'),
      );
    }

    return trackList
        .map((item) => _songFromTrack(item, lyricsSnippet))
        .whereType<Song>()
        .toList();
  }

  Map<String, dynamic> _decodeBody(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      throw FormatException('پاسخ JSON یک آبجکت نبود', raw);
    } on FormatException catch (e, st) {
      throw ApiException(
        'پاسخ سرویس تشخیص آهنگ قابل خواندن نبود.',
        cause: e,
        causeStackTrace: st,
      );
    }
  }

  /// آهنگ‌های ناقص نادیده گرفته می‌شوند اما خطایشان لاگ می‌شود؛
  /// یک رکورد خراب نباید کل نتیجه جستجو را از بین ببرد.
  Song? _songFromTrack(Object? item, String lyricsSnippet) {
    final track = item is Map ? item['track'] : null;
    if (track is! Map) {
      logError('LyricsService', ApiException('رکورد آهنگ نامعتبر: $item'));
      return null;
    }

    final trackId = track['track_id'];
    final title = track['track_name'];
    final artist = track['artist_name'];
    if (trackId == null || title is! String || artist is! String) {
      logError(
        'LyricsService',
        ApiException('فیلدهای الزامی آهنگ ناقص است: $track'),
      );
      return null;
    }

    return Song(
      id: 'mxm_$trackId',
      title: title,
      artist: artist,
      album: track['album_name'] as String?,
      coverUrl: (track['album_coverart_500x500'] ??
          track['album_coverart_350x350']) as String?,
      lyricsSnippet: lyricsSnippet,
    );
  }

  String _messageForApiStatus(int status) {
    switch (status) {
      case 401:
      case 403:
        return 'کلید API سرویس شعر معتبر نیست یا دسترسی ندارد.';
      case 402:
        return 'سهمیه روزانه سرویس شعر تمام شده است.';
      case 404:
        return 'برای این متن آهنگی پیدا نشد.';
      default:
        return 'سرویس تشخیص آهنگ خطا برگرداند (کد $status).';
    }
  }
}
