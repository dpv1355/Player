import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../services/database_service.dart';
import '../utils/app_exception.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;
  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  late Playlist _playlist;

  @override
  void initState() {
    super.initState();
    _playlist = widget.playlist;
  }

  /// حذف آهنگ با برگشت به حالت قبل در صورت شکست ذخیره‌سازی؛
  /// پیش‌از این خطای ذخیره بی‌صدا گم می‌شد و UI واقعیت را نشان نمی‌داد.
  Future<void> _removeSong(String songId) async {
    final index = _playlist.songs.indexWhere((s) => s.id == songId);
    if (index < 0) return;
    final removed = _playlist.songs[index];

    setState(() => _playlist.removeSong(songId));

    try {
      await DatabaseService.instance.savePlaylist(_playlist);
    } catch (e, st) {
      logError('PlaylistDetailScreen._removeSong', e, st);
      if (!mounted) return;
      setState(() => _restoreSong(removed, index));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userMessageFor(e))),
      );
    }
  }

  void _restoreSong(Song song, int index) {
    final position = index.clamp(0, _playlist.songs.length);
    _playlist.songs.insert(position, song);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_playlist.name),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 6,
              children: _playlist.tags
                  .map((t) => Chip(label: Text(t)))
                  .toList(),
            ),
          ),
          Expanded(
            child: _playlist.songs.isEmpty
                ? const Center(child: Text('این پلی‌لیست خالی است.'))
                : ListView.builder(
                    itemCount: _playlist.songs.length,
                    itemBuilder: (context, i) {
                      final song = _playlist.songs[i];
                      return ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(song.title),
                        subtitle: Text(song.artist),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _removeSong(song.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
