import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/music_provider.dart';
import '../widgets/glass.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key, required this.playlist});
  final Playlist playlist;
  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  late Future<List<Song>> _songs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _songs = context.read<MusicProvider>().playlistSongs(widget.playlist.id);

  @override
  Widget build(BuildContext context) {
    final m = context.read<MusicProvider>();
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(widget.playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
                TextButton(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    await m.deletePlaylist(widget.playlist);
                    nav.pop();
                  },
                  child: const Text('Delete'),
                ),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FutureBuilder<List<Song>>(
                  future: _songs,
                  builder: (context, snap) {
                    final list = snap.data ?? const <Song>[];
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (list.isEmpty) {
                      return Center(
                          child: Text('Empty. Add songs from the ⋮ menu in Library.',
                              style: TextStyle(color: hintColor(context))));
                    }
                    return Glass(
                      radius: 20,
                      child: ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) => SongTile(
                          song: list[i],
                          onTap: () => m.play(list[i], list),
                          onRemoveFromPlaylist: () async {
                            await m.removeFromPlaylist(widget.playlist.id, list[i]);
                            setState(_load);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const MiniPlayer(),
          ]),
        ),
      ),
    );
  }
}
