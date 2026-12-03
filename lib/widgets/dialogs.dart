import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/music_provider.dart';

Future<String?> promptName(BuildContext context, String title) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Name'),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Create')),
      ],
    ),
  );
}

Future<void> addToPlaylistDialog(BuildContext context, Song song) async {
  final m = context.read<MusicProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final choice = await showDialog<Object>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Add to playlist'),
      children: [
        for (final pl in m.playlists)
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, pl), child: Text(pl.name)),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, 'new'),
          child: Text('New playlist…',
              style: TextStyle(color: Theme.of(ctx).colorScheme.primary)),
        ),
      ],
    ),
  );
  if (choice == null) return;
  int? id;
  String name = '';
  if (choice is Playlist) {
    id = choice.id;
    name = choice.name;
  } else if (context.mounted) {
    final n = await promptName(context, 'New playlist');
    if (n == null || n.isEmpty) return;
    id = await m.createPlaylist(n);
    name = n;
  }
  if (id == null) return;
  await m.addToPlaylist(id, song);
  messenger.showSnackBar(SnackBar(content: Text('Added to $name')));
}
