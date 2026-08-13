import '../utils/map_parsing.dart';

/// مدل یک آهنگ در سیستم
class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? coverUrl;
  /// مسیر فایل محلی (در صورتی که کاربر خودش فایل قانونی آهنگ را اضافه کرده باشد)
  final String? localFilePath;
  /// شناسه ویدیوی یوتیوب برای موزیک ویدیو (در صورت وجود)
  final String? youtubeVideoId;
  /// آدرس پخش آنلاین قانونی (مثلاً از Spotify SDK یا Radio Javan API)
  final String? streamUrl;
  final String? lyricsSnippet;
  final DateTime addedAt;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.coverUrl,
    this.localFilePath,
    this.youtubeVideoId,
    this.streamUrl,
    this.lyricsSnippet,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  bool get isPlayable => localFilePath != null || streamUrl != null;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'coverUrl': coverUrl,
        'localFilePath': localFilePath,
        'youtubeVideoId': youtubeVideoId,
        'streamUrl': streamUrl,
        'lyricsSnippet': lyricsSnippet,
        'addedAt': addedAt.toIso8601String(),
      };

  factory Song.fromMap(Map<String, dynamic> map) => Song(
        id: requiredString(map, 'id', 'Song'),
        title: requiredString(map, 'title', 'Song'),
        artist: requiredString(map, 'artist', 'Song'),
        album: optionalString(map, 'album'),
        coverUrl: optionalString(map, 'coverUrl'),
        localFilePath: optionalString(map, 'localFilePath'),
        youtubeVideoId: optionalString(map, 'youtubeVideoId'),
        streamUrl: optionalString(map, 'streamUrl'),
        lyricsSnippet: optionalString(map, 'lyricsSnippet'),
        addedAt:
            DateTime.tryParse(optionalString(map, 'addedAt') ?? '') ??
                DateTime.now(),
      );
}
