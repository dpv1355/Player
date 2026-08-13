import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../services/database_service.dart';
import '../utils/app_exception.dart';
import 'playlist_detail_screen.dart';

/// نمایش همه پلی‌لیست‌ها، با امکان دسته‌بندی بر اساس تگ (نام خواننده)
class PlaylistsScreen extends StatefulWidget {
  const PlaylistsScreen({super.key});

  @override
  State<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends State<PlaylistsScreen> {
  List<Playlist> _playlists = [];
  bool _loading = true;
  String? _loadError;
  String? _selectedTagFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loadError = null);
    try {
      final data = await DatabaseService.instance.loadAllPlaylists();
      if (!mounted) return;
      setState(() {
        _playlists = data;
        _loading = false;
      });
    } catch (e, st) {
      // قبلاً خطای خواندن باعث می‌شد صفحه برای همیشه در حالت
      // loading بماند و خطا unhandled شود.
      logError('PlaylistsScreen._load', e, st);
      if (!mounted) return;
      setState(() {
        _loadError = userMessageFor(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
              const SizedBox(height: 12),
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('تلاش مجدد'),
              ),
            ],
          ),
        ),
      );
    }

    if (_playlists.isEmpty) {
      return const Center(
        child: Text(
          'هنوز پلی‌لیستی نساخته‌اید.\nاز بخش «تشخیص از شعر» یک آهنگ پیدا و ذخیره کنید.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final allTags = _playlists.expand((p) => p.tags).toSet().toList()..sort();
    final visiblePlaylists = _selectedTagFilter == null
        ? _playlists
        : _playlists.where((p) => p.tags.contains(_selectedTagFilter)).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: Column(
        children: [
          // فیلتر بر اساس تگ/خواننده
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _buildTagChip('همه', _selectedTagFilter == null,
                    () => setState(() => _selectedTagFilter = null)),
                ...allTags.map((tag) => _buildTagChip(
                      tag,
                      _selectedTagFilter == tag,
                      () => setState(() => _selectedTagFilter = tag),
                    )),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: visiblePlaylists.length,
              itemBuilder: (context, i) {
                final p = visiblePlaylists[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.queue_music),
                    ),
                    title: Text(p.name),
                    subtitle: Text('${p.songs.length} آهنگ  •  ${p.tags.join('، ')}'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlaylistDetailScreen(playlist: p),
                        ),
                      );
                      _load();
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

  Widget _buildTagChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
