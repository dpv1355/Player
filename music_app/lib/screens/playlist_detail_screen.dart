import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../services/database_service.dart';
import '../widgets/state_views.dart';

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

  Future<void> _removeSong(String songId) async {
    setState(() => _playlist.removeSong(songId));
    await DatabaseService.instance.savePlaylist(_playlist);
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
                ? const EmptyStateView('این پلی‌لیست خالی است.')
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
