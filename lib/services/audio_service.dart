/// Audio playback engine backed by [audioplayers].
///
/// Manages a queue, current track, play/pause/seek/previous/next,
/// shuffle and repeat modes. Listeners are notified whenever state changes
/// so the UI can stay in sync.
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/song.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isShuffle = false;
  bool _isRepeat = false;
  bool _isRepeatOne = false;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isLoaded = false;

  StreamSubscription? _positionSub;
  StreamSubscription? _stateSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _completeSub;

  // ---------- read-only getters ----------

  List<Song> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      _currentIndex >= 0 && _currentIndex < _queue.length
          ? _queue[_currentIndex]
          : null;

  bool get isPlaying => _player.state == PlayerState.playing;
  bool get isPaused => _player.state == PlayerState.paused;
  bool get isStopped => _player.state == PlayerState.stopped;
  bool get isShuffle => _isShuffle;
  bool get isRepeat => _isRepeat;
  bool get isRepeatOne => _isRepeatOne;

  Duration get position => _position;
  Duration get duration => _duration;
  bool get isLoaded => _isLoaded;
  double get progress =>
      _duration.inMilliseconds > 0
          ? _position.inMilliseconds / _duration.inMilliseconds
          : 0.0;

  static AudioService? _global;
  static AudioService get global => _global ??= AudioService._();

  AudioService._() {
    _positionSub = _player.onPositionChanged.listen((p) {
      _position = p;
      notifyListeners();
    });
    _durationSub = _player.onDurationChanged.listen((d) {
      _duration = d;
      notifyListeners();
    });
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      _isLoaded = state != PlayerState.stopped && state != PlayerState.completed;
      notifyListeners();
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (_isRepeatOne) {
        _loadCurrent();
      } else {
        _playNext();
      }
    });
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  // ---------- queue management ----------

  Future<void> loadQueue(List<Song> songs, {int startIndex = 0}) async {
    await _player.stop();
    _queue.clear();
    _queue.addAll(songs);

    if (_queue.isEmpty) {
      _currentIndex = -1;
      _isLoaded = false;
      notifyListeners();
      return;
    }

    _currentIndex = startIndex.clamp(0, _queue.length - 1);
    await _loadCurrent();
    notifyListeners();
  }

  Future<void> addToQueue(Song song, {bool playNow = false}) async {
    _queue.add(song);
    if (playNow || currentSong == null) {
      _currentIndex = _queue.length - 1;
      await _loadCurrent();
    }
    notifyListeners();
  }

  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _queue.removeAt(index);
    if (_currentIndex >= _queue.length) {
      _currentIndex = _queue.isEmpty ? -1 : _queue.length - 1;
    }
    if (_currentIndex >= 0) {
      await _loadCurrent();
    } else {
      await _player.stop();
      _isLoaded = false;
    }
    notifyListeners();
  }

  // ---------- playback ----------

  Future<void> _loadCurrent() async {
    final song = currentSong;
    if (song == null) return;
    await _player.stop();
    await _player.play(DeviceFileSource(song.path));
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> play() async {
    await _player.resume();
    notifyListeners();
  }

  Future<void> pause() async {
    await _player.pause();
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _isLoaded = false;
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) await pause();
    else await play();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    // If we're more than 3 seconds in, restart current track instead of going back.
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    _currentIndex = (_currentIndex - 1).remainder(_queue.length);
    if (_currentIndex < 0) _currentIndex = _queue.length - 1;
    await _loadCurrent();
  }

  Future<void> next() async => _playNext();

  Future<void> _playNext() async {
    if (_queue.isEmpty) return;
    if (_isRepeatOne) {
      await _loadCurrent();
      return;
    }
    _currentIndex = (_currentIndex + 1) % _queue.length;
    await _loadCurrent();
  }

  Future<void> playIndex(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _currentIndex = index;
    await _loadCurrent();
  }

  // ---------- shuffle / repeat ----------

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    if (!_isRepeat && !_isRepeatOne) {
      _isRepeat = true;
    } else if (_isRepeat && !_isRepeatOne) {
      _isRepeat = false;
      _isRepeatOne = true;
    } else {
      _isRepeatOne = false;
    }
    notifyListeners();
  }

  String repeatLabel() {
    if (_isRepeatOne) return 'Repeat One';
    if (_isRepeat) return 'Repeat All';
    return 'Off';
  }

  /// Shuffle the current queue deterministically and keep the current song playing.
  Future<void> shuffleQueue() async {
    if (_queue.length < 2) return;
    final current = currentSong;
    _queue.shuffle();
    if (current != null) {
      _currentIndex = _queue.indexWhere((s) => s.id == current.id);
      if (_currentIndex < 0) _currentIndex = 0;
    } else {
      _currentIndex = 0;
    }
    await _loadCurrent();
    notifyListeners();
  }
}
