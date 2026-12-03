import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/music_provider.dart';
import '../screens/player_screen.dart';
import 'glass.dart';

void openPlayer(BuildContext context) {
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) => const PlayerScreen(),
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  ));
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MusicProvider>();
    final s = m.current;
    if (s == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Glass(
        radius: 20,
        onTap: () => openPlayer(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 6, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(s.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: hintColor(context), fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: m.playing ? 'Pause' : 'Play',
                    onPressed: m.toggle,
                    icon: Icon(m.playing ? Icons.pause : Icons.play_arrow),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    onPressed: () => m.next(),
                    icon: const Icon(Icons.skip_next),
                  ),
                ],
              ),
            ),
            ValueListenableBuilder<Duration>(
              valueListenable: m.position,
              builder: (_, pos, __) {
                final total = m.duration.inMilliseconds;
                return LinearProgressIndicator(
                  minHeight: 2,
                  value: total <= 0 ? 0 : (pos.inMilliseconds / total).clamp(0.0, 1.0),
                  backgroundColor: Colors.transparent,
                  color: cs.primary,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
