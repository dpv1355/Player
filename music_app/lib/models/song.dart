import '../utils/safe_url.dart';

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
        id: map['id'],
        title: map['title'],
        artist: map['artist'],
        album: map['album'],
        coverUrl: safeHttpsUrl(map['coverUrl']?.toString()),
        localFilePath: map['localFilePath'],
        youtubeVideoId: map['youtubeVideoId'],
        streamUrl: map['streamUrl'],
        lyricsSnippet: map['lyricsSnippet'],
        addedAt: DateTime.tryParse(map['addedAt'] ?? '') ?? DateTime.now(),
      );
}
