import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/music_provider.dart';
import 'dialogs.dart';
import 'glass.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.active = false,
    this.onRemoveFromPlaylist,
  });

  final Song song;
  final VoidCallback onTap;
  final bool active;
  final VoidCallback? onRemoveFromPlaylist;

  @override
  Widget build(BuildContext context) {
    final m = context.read<MusicProvider>();
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      selected: active,
      selectedColor: cs.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          song.title.isEmpty ? '?' : String.fromCharCode(song.title.runes.first).toUpperCase(),
          style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${song.artist} · ${song.album}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: hintColor(context))),
      trailing: PopupMenuButton<String>(
        tooltip: 'More',
        onSelected: (v) {
          switch (v) {
            case 'fav':
              m.toggleFavorite(song);
            case 'playlist':
              addToPlaylistDialog(context, song);
            case 'unlist':
              onRemoveFromPlaylist?.call();
            case 'remove':
              m.removeSong(song);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
              value: 'fav', child: Text(song.favorite ? 'Remove favorite' : 'Add to favorites')),
          const PopupMenuItem(value: 'playlist', child: Text('Add to playlist')),
          if (onRemoveFromPlaylist != null)
            const PopupMenuItem(value: 'unlist', child: Text('Remove from this playlist')),
          const PopupMenuItem(value: 'remove', child: Text('Remove from library')),
        ],
      ),
    );
  }
}
