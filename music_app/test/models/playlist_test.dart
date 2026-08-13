import 'package:flutter_test/flutter_test.dart';
import 'package:pro_music_player/models/playlist.dart';
import 'package:pro_music_player/models/song.dart';

Song _song(String id, {String artist = 'خواننده'}) =>
    Song(id: id, title: 'عنوان $id', artist: artist);

void main() {
  group('Playlist', () {
    test('starts empty with defaults when songs/tags/createdAt are omitted',
        () {
      final before = DateTime.now();
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست');
      final after = DateTime.now();

      expect(playlist.songs, isEmpty);
      expect(playlist.tags, isEmpty);
      expect(playlist.createdAt.isBefore(before), isFalse);
      expect(playlist.createdAt.isAfter(after), isFalse);
    });

    test('addSong appends the song and tags it with the artist name', () {
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست');

      playlist.addSong(_song('s1', artist: 'ابی'));
      playlist.addSong(_song('s2', artist: 'داریوش'));

      expect(playlist.songs.map((s) => s.id), ['s1', 's2']);
      expect(playlist.tags, {'ابی', 'داریوش'});
    });

    test('addSong ignores a song that is already in the playlist', () {
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست');
      playlist.addSong(_song('s1', artist: 'ابی'));

      playlist.addSong(_song('s1', artist: 'خواننده دیگر'));

      expect(playlist.songs, hasLength(1));
      expect(playlist.tags, {'ابی'});
    });

    test('removeSong drops the matching song and keeps the rest', () {
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست')
        ..addSong(_song('s1'))
        ..addSong(_song('s2'));

      playlist.removeSong('s1');

      expect(playlist.songs.map((s) => s.id), ['s2']);
    });

    test('removeSong keeps the tag of the removed song', () {
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست')
        ..addSong(_song('s1', artist: 'ابی'));

      playlist.removeSong('s1');

      expect(playlist.songs, isEmpty);
      expect(playlist.tags, {'ابی'});
    });

    test('removeSong is a no-op for an unknown id', () {
      final playlist = Playlist(id: 'p1', name: 'پلی‌لیست')
        ..addSong(_song('s1'));

      playlist.removeSong('missing');

      expect(playlist.songs.map((s) => s.id), ['s1']);
    });

    test('groupByTag indexes every playlist under each of its tags', () {
      final a = Playlist(id: 'p1', name: 'الف', tags: {'ابی', 'پاپ'});
      final b = Playlist(id: 'p2', name: 'ب', tags: {'پاپ'});
      final c = Playlist(id: 'p3', name: 'ج');

      final grouped = Playlist.groupByTag([a, b, c]);

      expect(grouped.keys.toSet(), {'ابی', 'پاپ'});
      expect(grouped['ابی'], [a]);
      expect(grouped['پاپ'], [a, b]);
    });

    test('groupByTag returns an empty map for no playlists', () {
      expect(Playlist.groupByTag([]), isEmpty);
    });
  });
}
