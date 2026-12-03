import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../services/audio_service.dart';

/// Full-screen player with artwork, progress bar, and playback controls.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final AudioService _audio;
  bool _sliderActive = false;

  @override
  void initState() {
    super.initState();
    _audio = AudioService.global;
    _audio.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _audio.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() => setState(() {});

  String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final song = _audio.currentSong;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Now Playing'),
        centerTitle: true,
      ),
      body: song == null
          ? const Center(
              child: Text('No song selected. Open Library and add music.'))
          : Column(
              children: [
                // Artwork placeholder
                Expanded(
                  flex: 2,
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.album, size: 80),
                  ),
                ),
                // Title / artist
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        song.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${song.artist} · ${song.album}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Progress bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_format(_audio.position),
                              style: const TextStyle(fontSize: 12)),
                          Text(_format(_audio.duration),
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: colorScheme.primary,
                          inactiveTrackColor: Colors.grey.shade300,
                          thumbColor: colorScheme.primary,
                          trackHeight: 4,
                          thumbShape:
                              const RoundSliderThumbShape(enabledThumbRadius: 7),
                        ),
                        child: Slider(
                          value: _sliderActive
                              ? _audio.position.inMilliseconds.toDouble()
                              : _audio.progress.clamp(0.0, 1.0) *
                                  _audio.duration.inMilliseconds.toDouble(),
                          min: 0,
                          max: _audio.duration.inMilliseconds.toDouble(),
                          onChangeStart: (_) =>
                              setState(() => _sliderActive = true),
                          onChanged: (v) {
                            setState(() => _sliderActive = true);
                            _audio.seek(Duration(milliseconds: v.toInt()));
                          },
                          onChangeEnd: (v) {
                            _audio.seek(Duration(milliseconds: v.toInt()));
                            setState(() => _sliderActive = false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Control row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 36),
                      onPressed: _audio.previous,
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: Icon(
                        _audio.isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 48,
                      ),
                      onPressed: _audio.togglePlayPause,
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 36),
                      onPressed: _audio.next,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Shuffle / Repeat
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        _audio.isShuffle ? Icons.shuffle : Icons.shuffle_outlined,
                        color: _audio.isShuffle ? colorScheme.primary : null,
                      ),
                      onPressed: _audio.toggleShuffle,
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      icon: Icon(
                        Icons.repeat,
                        color: _audio.isRepeat || _audio.isRepeatOne
                            ? colorScheme.primary
                            : null,
                      ),
                      onPressed: _audio.toggleRepeat,
                      tooltip: _audio.repeatLabel(),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          icon: const Icon(Icons.queue_music),
          label: const Text('View Queue'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlaylistScreen()),
            );
          },
        ),
      ),
    );
  }
}
