import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/music_provider.dart';
import '../widgets/dialogs.dart';
import '../widgets/glass.dart';
import '../widgets/song_tile.dart';
import 'playlist_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int tab = 0;

  Map<String, List<Song>> _group(List<Song> l, String Function(Song) key) {
    final map = <String, List<Song>>{};
    for (final s in l) {
      map.putIfAbsent(key(s), () => []).add(s);
    }
    final keys = map.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final k in keys) k: map[k]!};
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MusicProvider>();
    final cur = m.current?.path;
    final list = m.filtered;
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget content;
    if (tab == 0) {
      content = list.isEmpty
          ? _Empty(m.songs.isEmpty ? 'No songs yet. Add music from Home.' : 'No matches.')
          : Glass(
              radius: 20,
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => SongTile(
                  song: list[i],
                  active: list[i].path == cur,
                  onTap: () => m.play(list[i], list),
                ),
              ),
            );
    } else if (tab == 1 || tab == 2) {
      final groups = _group(list, tab == 1 ? (s) => s.artist : (s) => s.album);
      content = groups.isEmpty
          ? const _Empty('Nothing to show.')
          : Glass(
              radius: 20,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ListView(children: [
                  for (final e in groups.entries)
                    ExpansionTile(
                      title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${e.value.length} songs',
                          style: TextStyle(color: hintColor(context))),
                      children: [
                        for (final s in e.value)
                          SongTile(
                              song: s,
                              active: s.path == cur,
                              onTap: () => m.play(s, e.value)),
                      ],
                    ),
                ]),
              ),
            );
    } else {
      content = Column(children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () async {
              final n = await promptName(context, 'New playlist');
              if (n != null && n.isNotEmpty) await m.createPlaylist(n);
            },
            child: const Text('New playlist'),
          ),
        ),
        Expanded(
          child: m.playlists.isEmpty
              ? const _Empty('No playlists yet.')
              : Glass(
                  radius: 20,
                  child: ListView(children: [
                    for (final pl in m.playlists)
                      ListTile(
                        title: Text(pl.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => PlaylistScreen(playlist: pl))),
                      ),
                  ]),
                ),
        ),
      ]);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Library',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextField(
                onChanged: m.setQuery,
                decoration: InputDecoration(
                  hintText: 'Search songs, artists, albums',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: dark ? 0.08 : 0.55),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Songs')),
                    ButtonSegment(value: 1, label: Text('Artists')),
                    ButtonSegment(value: 2, label: Text('Albums')),
                    ButtonSegment(value: 3, label: Text('Lists')),
                  ],
                  selected: {tab},
                  onSelectionChanged: (s) => setState(() => tab = s.first),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Center(
        child: Text(message, style: TextStyle(color: hintColor(context))),
      );
}
