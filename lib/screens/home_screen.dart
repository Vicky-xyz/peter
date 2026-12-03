import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../services/music_scanner.dart';
import 'player_screen.dart';
import 'playlist_screen.dart';
import 'settings_screen.dart';

/// Main navigation shell with a bottom bar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    LibraryScreen(),
    PlaylistScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.queue_music_outlined),
            selectedIcon: Icon(Icons.queue_music),
            label: 'Queue',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: const NowPlayingBar(),
      bottomNavigationBarTheme: const NavigationBarThemeData(height: 70),
    );
  }
}

/// Library tab: browse scanned songs, add to queue, play.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final List<Song> _library = [];
  final List<Song> _queue = [];
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _library.where((s) {
      final q = _query.toLowerCase();
      return s.title.toLowerCase().contains(q) ||
          s.artist.toLowerCase().contains(q) ||
          s.album.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _addSongs,
            tooltip: 'Add music',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search songs, artists, albums',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: _library.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.music_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          'No songs yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap + to add music files or a folder.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Add Music'),
                          onPressed: _addSongs,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final song = filtered[i];
                      final inQueue = _queue.any((q) => q.id == song.id);
                      return ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(song.title),
                        subtitle: Text('${song.artist} • ${song.album}'),
                        trailing: Icon(
                          inQueue ? Icons.check_circle : Icons.add,
                          color: inQueue ? Colors.green : null,
                        ),
                        onTap: () {
                          if (!inQueue) {
                            setState(() => _queue.add(song));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added "${song.title}"')),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
          if (_queue.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  const Icon(Icons.queue_music, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_queue.length} song${_queue.length == 1 ? '' : 's'} in queue',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final audio = AudioService.global;
                      await audio.loadQueue(_queue, startIndex: 0);
                      if (!mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PlayerScreen()),
                      );
                    },
                    child: const Text('Play Queue'),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _addSongs() async {
    final songs = await MusicScanner.pickFiles();
    if (songs.isEmpty) return;
    setState(() {
      _library.addAll(songs);
      _library.sort((a, b) => a.title.compareTo(b.title));
    });
  }
}

/// Now-playing mini bar docked above the bottom navigation.
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PlayerScreen()),
          );
        },
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Icon(Icons.music_note, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Now Playing',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'No song playing',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
