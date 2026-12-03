import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer player = AudioPlayer();

  Future<void> play(String path) => player.play(DeviceFileSource(path));
  Future<void> pause() => player.pause();
  Future<void> resume() => player.resume();
  Future<void> stop() => player.stop();
  Future<void> seek(Duration d) => player.seek(d);
  Future<void> dispose() => player.dispose();
}
