import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../database/music_database.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../services/music_scanner.dart';

enum RepeatMode { off, all, one }

class MusicProvider extends ChangeNotifier {
  final _audio = AudioService();
  final _rng = Random();

  List<Song> songs = [];
  List<Playlist> playlists = [];
  String query = '';
  bool importing = false;
  String? error;

  List<Song> queue = [];
  int index = -1;
  bool playing = false;
  bool shuffle = false;
  RepeatMode repeat = RepeatMode.off;
  Duration duration = Duration.zero;
  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);

  Timer? _sleep;
  DateTime? sleepEndsAt;

  Song? get current => (index >= 0 && index < queue.length) ? queue[index] : null;
  List<Song> get favorites => songs.where((s) => s.favorite).toList();
  List<Song> get recent {
    final l = [...songs]..sort((a, b) => b.added.compareTo(a.added));
    return l.take(10).toList();
  }

  List<Song> get filtered {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return songs;
    return songs
        .where((s) =>
            s.title.toLowerCase().contains(q) ||
            s.artist.toLowerCase().contains(q) ||
            s.album.toLowerCase().contains(q))
        .toList();
  }

  Future<void> init() async {
    await _reload();
    final pl = _audio.player;
    pl.onPositionChanged.listen((d) => position.value = d);
    pl.onDurationChanged.listen((d) {
      duration = d;
      notifyListeners();
    });
    pl.onPlayerStateChanged.listen((s) {
      final now = s == PlayerState.playing;
      if (now != playing) {
        playing = now;
        notifyListeners();
      }
    });
    pl.onPlayerComplete.listen((_) => _onComplete());
  }

  Future<void> _reload() async {
    songs = await MusicDatabase.songs();
    playlists = await MusicDatabase.playlists();
    notifyListeners();
  }

  void clearError() => error = null;

  // ---- import ----
  Future<void> addFiles() => _import(MusicScanner.pickFiles);
  Future<void> addFolder() => _import(MusicScanner.scanFolder);

  Future<void> _import(Future<List<Song>> Function() source) async {
    importing = true;
    notifyListeners();
    try {
      final found = await source();
      if (found.isNotEmpty) await MusicDatabase.insertSongs(found);
      await _reload();
    } catch (e) {
      error = 'Import failed: $e';
    } finally {
      importing = false;
      notifyListeners();
    }
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  // ---- playback ----
  Future<void> play(Song s, List<Song> list) async {
    queue = List.of(list);
    index = queue.indexWhere((x) => x.path == s.path);
    if (index < 0) {
      queue = [s];
      index = 0;
    }
    await _start();
  }

  Future<void> _start() async {
    final s = current;
    if (s == null) return;
    position.value = Duration.zero;
    duration = Duration.zero;
    if (!File(s.path).existsSync()) {
      error = 'File not found: ${s.title}';
      playing = false;
      notifyListeners();
      return;
    }
    try {
      await _audio.play(s.path);
    } catch (e) {
      error = 'Cannot play ${s.title}';
    }
    notifyListeners();
  }

  Future<void> toggle() async {
    if (current == null) return;
    final st = _audio.player.state;
    if (playing) {
      await _audio.pause();
    } else if (st == PlayerState.paused) {
      await _audio.resume();
    } else {
      await _start();
    }
  }

  Future<void> next({bool auto = false}) async {
    if (queue.isEmpty) return;
    var i = index + 1;
    if (shuffle && queue.length > 1) {
      do {
        i = _rng.nextInt(queue.length);
      } while (i == index);
    } else if (i >= queue.length) {
      if (repeat == RepeatMode.all || !auto) {
        i = 0;
      } else {
        await _audio.stop();
        playing = false;
        position.value = Duration.zero;
        notifyListeners();
        return;
      }
    }
    index = i;
    await _start();
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    if (position.value > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    index = (index - 1 + queue.length) % queue.length;
    await _start();
  }

  Future<void> seek(Duration d) async {
    position.value = d;
    await _audio.seek(d);
  }

  void _onComplete() {
    if (repeat == RepeatMode.one) {
      _start();
    } else {
      next(auto: true);
    }
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    notifyListeners();
  }

  void cycleRepeat() {
    repeat = RepeatMode.values[(repeat.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  // ---- sleep timer ----
  void setSleepTimer(int minutes) {
    _sleep?.cancel();
    if (minutes <= 0) {
      sleepEndsAt = null;
    } else {
      sleepEndsAt = DateTime.now().add(Duration(minutes: minutes));
      _sleep = Timer(Duration(minutes: minutes), () async {
        await _audio.pause();
        sleepEndsAt = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // ---- library ----
  Future<void> toggleFavorite(Song s) async {
    s.favorite = !s.favorite;
    await MusicDatabase.setFavorite(s.path, s.favorite);
    notifyListeners();
  }

  Future<void> removeSong(Song s) async {
    if (current?.path == s.path) {
      await _audio.stop();
      queue = [];
      index = -1;
    }
    await MusicDatabase.deleteSong(s.path);
    await _reload();
  }

  Future<void> clearLibrary() async {
    await _audio.stop();
    queue = [];
    index = -1;
    await MusicDatabase.clearSongs();
    await _reload();
  }

  // ---- playlists ----
  Future<int> createPlaylist(String name) async {
    final id = await MusicDatabase.createPlaylist(name);
    await _reload();
    return id;
  }

  Future<void> deletePlaylist(Playlist pl) async {
    await MusicDatabase.deletePlaylist(pl.id);
    await _reload();
  }

  Future<void> addToPlaylist(int id, Song s) => MusicDatabase.addToPlaylist(id, s.path);
  Future<void> removeFromPlaylist(int id, Song s) =>
      MusicDatabase.removeFromPlaylist(id, s.path);
  Future<List<Song>> playlistSongs(int id) => MusicDatabase.playlistSongs(id);

  @override
  void dispose() {
    _sleep?.cancel();
    _audio.dispose();
    super.dispose();
  }
}
