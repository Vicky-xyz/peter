import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/music_provider.dart';
import '../widgets/glass.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MusicProvider>();
    final s = m.current;
    final cs = Theme.of(context).colorScheme;
    if (s == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.maybePop(context);
      });
      return const Scaffold();
    }
    final side = min(MediaQuery.sizeOf(context).width - 56, 340.0);
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Close player',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 30),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: side,
                    height: side,
                    child: Glass(
                      radius: 32,
                      child: Center(
                        child: Text(
                          String.fromCharCode(s.title.runes.first).toUpperCase(),
                          style: TextStyle(
                              fontSize: side * 0.4,
                              fontWeight: FontWeight.w800,
                              color: cs.primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(s.title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${s.artist} · ${s.album}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: hintColor(context))),
                  const SizedBox(height: 20),
                  _SeekBar(m: m),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    IconButton(
                      tooltip: 'Shuffle',
                      isSelected: m.shuffle,
                      color: m.shuffle ? cs.primary : hintColor(context),
                      onPressed: m.toggleShuffle,
                      icon: const Icon(Icons.shuffle),
                    ),
                    IconButton(
                      tooltip: 'Previous',
                      iconSize: 34,
                      onPressed: m.previous,
                      icon: const Icon(Icons.skip_previous),
                    ),
                    IconButton.filled(
                      tooltip: m.playing ? 'Pause' : 'Play',
                      iconSize: 38,
                      padding: const EdgeInsets.all(16),
                      onPressed: m.toggle,
                      icon: Icon(m.playing ? Icons.pause : Icons.play_arrow),
                    ),
                    IconButton(
                      tooltip: 'Next',
                      iconSize: 34,
                      onPressed: () => m.next(),
                      icon: const Icon(Icons.skip_next),
                    ),
                    IconButton(
                      tooltip: 'Repeat: ${m.repeat.name}',
                      color: m.repeat == RepeatMode.off ? hintColor(context) : cs.primary,
                      onPressed: m.cycleRepeat,
                      icon: Icon(m.repeat == RepeatMode.one ? Icons.repeat_one : Icons.repeat),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    TextButton(
                      onPressed: () => m.toggleFavorite(s),
                      child: Text(s.favorite ? 'Favorited' : 'Favorite'),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<int>(
                      tooltip: 'Sleep timer',
                      onSelected: m.setSleepTimer,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 0, child: Text('Off')),
                        PopupMenuItem(value: 15, child: Text('15 minutes')),
                        PopupMenuItem(value: 30, child: Text('30 minutes')),
                        PopupMenuItem(value: 60, child: Text('60 minutes')),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Text(
                          m.sleepEndsAt == null
                              ? 'Sleep timer'
                              : 'Sleep at ${TimeOfDay.fromDateTime(m.sleepEndsAt!).format(context)}',
                          style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.m});
  final MusicProvider m;
  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? drag;

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final total = max(m.duration.inMilliseconds, 1).toDouble();
    return ValueListenableBuilder<Duration>(
      valueListenable: m.position,
      builder: (_, pos, __) {
        final v = (drag ?? pos.inMilliseconds.toDouble()).clamp(0.0, total);
        return Column(children: [
          Slider(
            value: v,
            max: total,
            onChanged: (x) => setState(() => drag = x),
            onChangeEnd: (x) {
              m.seek(Duration(milliseconds: x.round()));
              setState(() => drag = null);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(fmt(Duration(milliseconds: v.round())),
                  style: TextStyle(color: hintColor(context), fontSize: 12)),
              Text(fmt(m.duration), style: TextStyle(color: hintColor(context), fontSize: 12)),
            ]),
          ),
        ]);
      },
    );
  }
}
