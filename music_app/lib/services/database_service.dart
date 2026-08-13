import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../utils/app_exception.dart';
import '../utils/map_parsing.dart';

/// مدیریت ذخیره‌سازی محلی پلی‌لیست‌ها، آهنگ‌ها و تگ‌ها.
///
/// همه متدهای عمومی در صورت خطا [StorageException] پرتاب می‌کنند تا
/// لایه UI بتواند به کاربر اطلاع بدهد (و خطا بی‌صدا گم نشود).
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  Database? _db;

  DatabaseService._internal();

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    return _db = await _initDb();
  }

  Future<Database> _initDb() async {
    try {
      final path = join(await getDatabasesPath(), 'music_app.db');
      return await openDatabase(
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
    } on DatabaseException catch (e, st) {
      throw StorageException(
        'پایگاه داده محلی باز نشد.',
        cause: e,
        causeStackTrace: st,
      );
    }
  }

  /// ذخیره پلی‌لیست همراه آهنگ‌ها و تگ‌ها. همه نوشتن‌ها در یک تراکنش
  /// انجام می‌شود تا خطای وسط کار، رکورد نیمه‌کاره باقی نگذارد.
  Future<void> savePlaylist(Playlist playlist) async {
    await _guard('ذخیره پلی‌لیست انجام نشد.', 'savePlaylist', () async {
      final db = await database;
      await db.transaction((txn) async {
        await txn.insert('playlists', {
          'id': playlist.id,
          'name': playlist.name,
          'createdAt': playlist.createdAt.toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        for (final song in playlist.songs) {
          await txn.insert('songs', song.toMap(),
              conflictAlgorithm: ConflictAlgorithm.replace);
          await txn.insert(
            'playlist_songs',
            {'playlistId': playlist.id, 'songId': song.id},
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        for (final tag in playlist.tags) {
          await txn.insert(
            'playlist_tags',
            {'playlistId': playlist.id, 'tag': tag},
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
    });
  }

  Future<List<Playlist>> loadAllPlaylists() async {
    return _guard('خواندن پلی‌لیست‌ها انجام نشد.', 'loadAllPlaylists',
        () async {
      final db = await database;
      final playlistRows = await db.query('playlists');
      final List<Playlist> result = [];

      for (final row in playlistRows) {
        final playlistId = requiredString(row, 'id', 'playlists');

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
          name: requiredString(row, 'name', 'playlists'),
          createdAt: DateTime.tryParse(
                  optionalString(row, 'createdAt') ?? '') ??
              DateTime.now(),
          songs: songRows.map(Song.fromMap).toList(),
          tags: tagRows
              .map((r) => requiredString(r, 'tag', 'playlist_tags'))
              .toSet(),
        ));
      }

      return result;
    });
  }

  /// حذف پلی‌لیست و همه ارجاع‌های آن؛ در یک تراکنش تا ارجاع یتیم نماند.
  Future<void> deletePlaylist(String playlistId) async {
    await _guard('حذف پلی‌لیست انجام نشد.', 'deletePlaylist', () async {
      final db = await database;
      await db.transaction((txn) async {
        await txn.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
        await txn.delete('playlist_songs',
            where: 'playlistId = ?', whereArgs: [playlistId]);
        await txn.delete('playlist_tags',
            where: 'playlistId = ?', whereArgs: [playlistId]);
      });
    });
  }

  /// خطاهای sqflite/تبدیل داده را به [StorageException] با پیام کاربرپسند
  /// تبدیل می‌کند و علت اصلی را لاگ می‌کند.
  Future<T> _guard<T>(
    String message,
    String context,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on AppException catch (e, st) {
      logError('DatabaseService.$context', e, st);
      rethrow;
    } catch (e, st) {
      final wrapped =
          StorageException(message, cause: e, causeStackTrace: st);
      logError('DatabaseService.$context', wrapped, st);
      throw wrapped;
    }
  }
}
