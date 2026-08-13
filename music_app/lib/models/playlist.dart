import 'song.dart';

/// یک پلی‌لیست کاربر. هر پلی‌لیست می‌تواند تگ‌هایی داشته باشد
/// (مثلاً نام خواننده، ژانر) که برای دسته‌بندی خودکار استفاده می‌شود.
class Playlist {
  final String id;
  String name;
  final List<Song> songs;
  /// تگ‌ها شامل نام خواننده و برچسب‌های دیگر برای دسته‌بندی
  final Set<String> tags;
  final DateTime createdAt;

  Playlist({
    required this.id,
    required this.name,
    List<Song>? songs,
    Set<String>? tags,
    DateTime? createdAt,
  })  : songs = songs ?? [],
        tags = tags ?? {},
        createdAt = createdAt ?? DateTime.now();

  /// افزودن آهنگ به پلی‌لیست + تگ خودکار با نام خواننده
  void addSong(Song song) {
    if (songs.any((s) => s.id == song.id)) return;
    songs.add(song);
    tags.add(song.artist);
  }

  void removeSong(String songId) {
    songs.removeWhere((s) => s.id == songId);
  }

  /// دسته‌بندی پلی‌لیست‌ها بر اساس یک تگ مشترک (مثلاً نام خواننده)
  static Map<String, List<Playlist>> groupByTag(List<Playlist> playlists) {
    final Map<String, List<Playlist>> grouped = {};
    for (final p in playlists) {
      for (final tag in p.tags) {
        grouped.putIfAbsent(tag, () => []).add(p);
      }
    }
    return grouped;
  }
}
