import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/song.dart';
import '../models/playlist.dart';

/// مدیریت ذخیره‌سازی محلی پلی‌لیست‌ها، آهنگ‌ها و تگ‌ها
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  Database? _db;

  DatabaseService._internal();

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'music_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE playlists (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE songs (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            artist TEXT NOT NULL,
            album TEXT,
            coverUrl TEXT,
            localFilePath TEXT,
            youtubeVideoId TEXT,
            streamUrl TEXT,
            lyricsSnippet TEXT,
            addedAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE playlist_songs (
            playlistId TEXT NOT NULL,
            songId TEXT NOT NULL,
            PRIMARY KEY (playlistId, songId)
          )
        ''');
        await db.execute('''
          CREATE TABLE playlist_tags (
            playlistId TEXT NOT NULL,
            tag TEXT NOT NULL,
            PRIMARY KEY (playlistId, tag)
          )
        ''');
      },
    );
  }

  Future<void> savePlaylist(Playlist playlist) async {
    final db = await database;
    await db.insert('playlists', {
      'id': playlist.id,
      'name': playlist.name,
      'createdAt': playlist.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    for (final song in playlist.songs) {
      await db.insert('songs', song.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      await db.insert(
        'playlist_songs',
        {'playlistId': playlist.id, 'songId': song.id},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    for (final tag in playlist.tags) {
      await db.insert(
        'playlist_tags',
        {'playlistId': playlist.id, 'tag': tag},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<Playlist>> loadAllPlaylists() async {
    final db = await database;
    final playlistRows = await db.query('playlists');
    final List<Playlist> result = [];

    for (final row in playlistRows) {
      final playlistId = row['id'] as String;

      final songRows = await db.rawQuery('''
        SELECT s.* FROM songs s
        INNER JOIN playlist_songs ps ON ps.songId = s.id
        WHERE ps.playlistId = ?
      ''', [playlistId]);

      final tagRows = await db.query(
        'playlist_tags',
        where: 'playlistId = ?',
        whereArgs: [playlistId],
      );

      result.add(Playlist(
        id: playlistId,
        name: row['name'] as String,
        createdAt: DateTime.parse(row['createdAt'] as String),
        songs: songRows.map((r) => Song.fromMap(r)).toList(),
        tags: tagRows.map((r) => r['tag'] as String).toSet(),
      ));
    }

    return result;
  }

  Future<void> deletePlaylist(String playlistId) async {
    final db = await database;
    await db.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
    await db.delete('playlist_songs',
        where: 'playlistId = ?', whereArgs: [playlistId]);
    await db.delete('playlist_tags',
        where: 'playlistId = ?', whereArgs: [playlistId]);
  }
}
