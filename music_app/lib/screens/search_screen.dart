import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/song.dart';
import '../services/lyrics_service.dart';
import '../utils/app_exception.dart';
import 'song_detail_screen.dart';

/// صفحه‌ای که کاربر بخشی از شعر یک آهنگ را وارد می‌کند
/// و برنامه آهنگ (و در صورت وجود موزیک ویدیوی رسمی آن) را پیدا می‌کند
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _lyricsService = LyricsService();

  bool _loading = false;
  String? _error;
  List<Song> _results = [];

  Future<void> _search() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final results = await _lyricsService.searchByLyrics(text);
      if (!mounted) return;
      setState(() => _results = results);
    } catch (e, st) {
      // پیام دقیق خطا (شبکه، کلید API، پاسخ نامعتبر) به کاربر نشان
      // داده می‌شود و علت اصلی برای دیباگ لاگ می‌شود.
      logError('SearchScreen._search', e, st);
      if (!mounted) return;
      setState(() => _error = userMessageFor(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'بخشی از شعر آهنگ را بنویسید',
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'مثلاً: دلم گرفته از این روزهای بی‌تو...',
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _search(),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _loading ? null : _search,
            icon: const Icon(Icons.search),
            label: Text(_loading ? 'در حال جستجو...' : 'پیدا کن'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, i) {
                      final song = _results[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: song.coverUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: song.coverUrl!,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 48,
                                    height: 48,
                                    color: Colors.white10,
                                    child: const Icon(Icons.music_note),
                                  ),
                          ),
                          title: Text(song.title),
                          subtitle: Text(song.artist),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SongDetailScreen(song: song),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
