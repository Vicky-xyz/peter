import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/audio_service.dart';

/// Current playback queue with remove, reorder-by-tap-to-play, and clear.
class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  late final AudioService _audio;

  @override
  void initState() {
    super.initState();
    _audio = AudioService.global;
    _audio.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _audio.removeListener(() {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queue = _audio.queue;
    final current = _audio.currentSong;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue'),
        actions: [
          if (queue.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await _audio.loadQueue([]);
                if (!mounted) return;
                Navigator.pop(context);
              },
              tooltip: 'Clear queue',
            ),
        ],
      ),
      body: queue.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.queue_music, size: 56, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Queue is empty'),
                  Text(
                    'Add songs from the Library tab.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              )
          : ListView.builder(
              itemCount: queue.length,
              itemBuilder: (context, i) {
                final song = queue[i];
                final isCurrent = current != null && song.id == current.id;
                return ListTile(
                  leading: CircleAvatar(
                    child: Text('${i + 1}'),
                  ),
                  title: Text(
                    song.title,
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.bold : null,
                      color: isCurrent ? Theme.of(context).colorScheme.primary : null,
                    ),
                  ),
                  subtitle: Text(
                    '${song.artist} ${isCurrent ? ' • playing' : ''}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCurrent)
                        Icon(
                          _audio.isPlaying
                              ? Icons.pause_circle
                              : Icons.play_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () async {
                          await _audio.removeFromQueue(i);
                          if (!mounted) return;
                          setState(() {});
                        },
                        tooltip: 'Remove from queue',
                      ),
                    ],
                  ),
                  onTap: () async {
                    await _audio.playIndex(i);
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PlayerScreen()),
                    );
                  },
                );
              },
            ),
    );
  }
}
