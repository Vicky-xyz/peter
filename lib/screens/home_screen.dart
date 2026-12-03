import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/music_provider.dart';
import '../widgets/glass.dart';
import '../widgets/song_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MusicProvider>();
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          children: [
            Text('Your music', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              m.songs.isEmpty
                  ? 'Plays local files offline. Nothing is uploaded.'
                  : '${m.songs.length} songs · ${m.playlists.length} playlists',
              style: TextStyle(color: hintColor(context)),
            ),
            const SizedBox(height: 20),
            Row(children: [
              FilledButton(
                onPressed: m.importing ? null : m.addFiles,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(m.importing ? 'Importing…' : 'Add music'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: m.importing ? null : m.addFolder,
                child: const Text('Scan a folder'),
              ),
            ]),
            if (m.songs.isNotEmpty) ...[
              if (m.favorites.isNotEmpty)
                _Section(title: 'Favorites', songs: m.favorites),
              _Section(title: 'Recently added', songs: m.recent),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.songs});
  final String title;
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    final m = context.read<MusicProvider>();
    final cur = context.select<MusicProvider, String?>((p) => p.current?.path);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        Text(title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Glass(
          radius: 20,
          child: Column(children: [
            for (final s in songs)
              SongTile(song: s, active: s.path == cur, onTap: () => m.play(s, songs)),
          ]),
        ),
      ],
    );
  }
}
