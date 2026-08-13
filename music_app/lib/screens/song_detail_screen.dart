import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../services/youtube_service.dart';
import '../services/database_service.dart';
import '../utils/app_exception.dart';

/// صفحه جزئیات یک آهنگ: نمایش کاور، موزیک ویدیوی رسمی (در صورت وجود)
/// و امکان افزودن به پلی‌لیست دلخواه با تگ خودکار نام خواننده
class SongDetailScreen extends StatefulWidget {
  final Song song;
  const SongDetailScreen({super.key, required this.song});

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  final _youtubeService = YoutubeService();
  YoutubePlayerController? _ytController;
  bool _loadingVideo = true;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    try {
      final videoId = await _youtubeService.findMusicVideoId(
        title: widget.song.title,
        artist: widget.song.artist,
      );
      if (videoId != null && mounted) {
        _ytController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
        );
      }
    } catch (e, st) {
      // بدون این catch، خطای یوتیوب باعث می‌شد لودینگ همیشگی شود
      // و خطا unhandled بماند. خطای ویدیو از «پیدا نشد» جدا نشان داده می‌شود.
      logError('SongDetailScreen._loadVideo', e, st);
      if (mounted) _videoError = userMessageFor(e);
    } finally {
      if (mounted) setState(() => _loadingVideo = false);
    }
  }

  Future<void> _addToPlaylist() async {
    final List<Playlist> playlists;
    try {
      playlists = await DatabaseService.instance.loadAllPlaylists();
    } catch (e, st) {
      logError('SongDetailScreen._addToPlaylist', e, st);
      _showSnack(userMessageFor(e));
      return;
    }

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'افزودن به پلی‌لیست  •  تگ: ${widget.song.artist}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...playlists.map((p) => ListTile(
                      leading: const Icon(Icons.queue_music),
                      title: Text(p.name),
                      subtitle: Text(p.tags.join('، ')),
                      onTap: () async {
                        p.addSong(widget.song);
                        try {
                          await DatabaseService.instance.savePlaylist(p);
                        } catch (e, st) {
                          logError('SongDetailScreen.addSong', e, st);
                          p.removeSong(widget.song.id);
                          if (context.mounted) Navigator.pop(context);
                          _showSnack(userMessageFor(e));
                          return;
                        }
                        if (context.mounted) Navigator.pop(context);
                        // پیام موفقیت فقط پس از ذخیره موفق نمایش داده می‌شود.
                        _showSnack('به «${p.name}» اضافه شد');
                      },
                    )),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.add_circle_outline),
                  title: const Text('پلی‌لیست جدید'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _createNewPlaylistAndAdd();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _createNewPlaylistAndAdd() async {
    final nameController = TextEditingController(text: widget.song.artist);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نام پلی‌لیست جدید'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'مثلاً: بهترین‌های ...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: const Text('ایجاد'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final playlist = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    // تگ خودکار: نام خواننده به‌عنوان برچسب دسته‌بندی
    playlist.addSong(widget.song);

    try {
      await DatabaseService.instance.savePlaylist(playlist);
    } catch (e, st) {
      logError('SongDetailScreen._createNewPlaylistAndAdd', e, st);
      _showSnack(userMessageFor(e));
      return;
    }
    _showSnack('پلی‌لیست «$name» ساخته شد و آهنگ اضافه شد');
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    return Scaffold(
      appBar: AppBar(title: Text(song.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: song.coverUrl != null
                  ? CachedNetworkImage(
                      imageUrl: song.coverUrl!,
                      width: 220,
                      height: 220,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 220,
                      height: 220,
                      color: Colors.white10,
                      child: const Icon(Icons.music_note, size: 64),
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            song.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            song.artist,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // بخش موزیک ویدیو
          const Text('موزیک ویدیو', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_loadingVideo)
            const Center(child: CircularProgressIndicator())
          else if (_ytController != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: YoutubePlayer(controller: _ytController!),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: _videoError == null
                  ? const Text('موزیک ویدیوی رسمی برای این آهنگ پیدا نشد.')
                  : Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.redAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _videoError!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'تلاش مجدد',
                          onPressed: () {
                            setState(() {
                              _videoError = null;
                              _loadingVideo = true;
                            });
                            _loadVideo();
                          },
                        ),
                      ],
                    ),
            ),

          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _addToPlaylist,
            icon: const Icon(Icons.playlist_add),
            label: const Text('افزودن به پلی‌لیست'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }
}
