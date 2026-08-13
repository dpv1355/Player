import 'package:flutter_test/flutter_test.dart';
import 'package:pro_music_player/models/song.dart';

void main() {
  group('Song', () {
    test('addedAt defaults to now when not provided', () {
      final before = DateTime.now();
      final song = Song(id: '1', title: 'یک', artist: 'خواننده');
      final after = DateTime.now();

      expect(song.addedAt.isBefore(before), isFalse);
      expect(song.addedAt.isAfter(after), isFalse);
    });

    test('isPlayable is true only with a local file or a stream url', () {
      final none = Song(id: '1', title: 't', artist: 'a');
      final local = Song(
        id: '2',
        title: 't',
        artist: 'a',
        localFilePath: '/music/t.mp3',
      );
      final stream = Song(
        id: '3',
        title: 't',
        artist: 'a',
        streamUrl: 'https://example.com/t.mp3',
      );

      expect(none.isPlayable, isFalse);
      expect(local.isPlayable, isTrue);
      expect(stream.isPlayable, isTrue);
    });

    test('toMap serialises every field with an ISO-8601 addedAt', () {
      final song = Song(
        id: 'mxm_1',
        title: 'عنوان',
        artist: 'خواننده',
        album: 'آلبوم',
        coverUrl: 'https://example.com/cover.jpg',
        localFilePath: '/music/a.mp3',
        youtubeVideoId: 'abc123',
        streamUrl: 'https://example.com/a.mp3',
        lyricsSnippet: 'بخشی از شعر',
        addedAt: DateTime.utc(2024, 5, 6, 7, 8, 9),
      );

      expect(song.toMap(), {
        'id': 'mxm_1',
        'title': 'عنوان',
        'artist': 'خواننده',
        'album': 'آلبوم',
        'coverUrl': 'https://example.com/cover.jpg',
        'localFilePath': '/music/a.mp3',
        'youtubeVideoId': 'abc123',
        'streamUrl': 'https://example.com/a.mp3',
        'lyricsSnippet': 'بخشی از شعر',
        'addedAt': '2024-05-06T07:08:09.000Z',
      });
    });

    test('fromMap(toMap()) round-trips all fields', () {
      final original = Song(
        id: 'id-1',
        title: 'عنوان',
        artist: 'خواننده',
        album: 'آلبوم',
        coverUrl: 'https://example.com/cover.jpg',
        localFilePath: '/music/a.mp3',
        youtubeVideoId: 'abc123',
        streamUrl: 'https://example.com/a.mp3',
        lyricsSnippet: 'شعر',
        addedAt: DateTime.utc(2024, 1, 2, 3, 4, 5),
      );

      final restored = Song.fromMap(original.toMap());

      expect(restored.toMap(), original.toMap());
      expect(restored.addedAt, original.addedAt);
    });

    test('fromMap keeps optional fields null', () {
      final song = Song.fromMap({
        'id': 'id-2',
        'title': 'عنوان',
        'artist': 'خواننده',
        'addedAt': '2024-01-02T03:04:05.000Z',
      });

      expect(song.album, isNull);
      expect(song.coverUrl, isNull);
      expect(song.localFilePath, isNull);
      expect(song.youtubeVideoId, isNull);
      expect(song.streamUrl, isNull);
      expect(song.lyricsSnippet, isNull);
      expect(song.isPlayable, isFalse);
    });

    test('fromMap falls back to now for a missing or invalid addedAt', () {
      final before = DateTime.now();
      final missing = Song.fromMap({'id': '1', 'title': 't', 'artist': 'a'});
      final invalid = Song.fromMap(
        {'id': '2', 'title': 't', 'artist': 'a', 'addedAt': 'not-a-date'},
      );
      final after = DateTime.now();

      for (final song in [missing, invalid]) {
        expect(song.addedAt.isBefore(before), isFalse);
        expect(song.addedAt.isAfter(after), isFalse);
      }
    });
  });
}
