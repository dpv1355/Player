import 'package:flutter/material.dart';
import 'search_screen.dart';
import 'playlists_screen.dart';
import 'settings_screen.dart';
import '../widgets/connection_status_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    SearchScreen(),
    PlaylistsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('موزیک پلیر حرفه‌ای'),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(left: 12),
            child: ConnectionStatusBadge(),
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.lyrics_outlined),
            label: 'تشخیص از شعر',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.queue_music_outlined),
            label: 'پلی‌لیست‌ها',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'تنظیمات',
          ),
        ],
      ),
    );
  }
}
