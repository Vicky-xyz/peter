import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../models/song.dart';

class MusicScanner {
  static const exts = {'.mp3', '.m4a', '.aac', '.wav', '.flac', '.ogg', '.opus', '.wma'};

  /// Pick individual audio files.
  static Future<List<Song>> pickFiles() async {
    final r = await FilePicker.platform
        .pickFiles(type: FileType.audio, allowMultiple: true);
    if (r == null) return [];
    return r.files.where((f) => f.path != null).map((f) => fromPath(f.path!)).toList();
  }

  /// Pick a folder and scan recursively.
  static Future<List<Song>> scanFolder() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) return [];
    final out = <Song>[];
    try {
      await for (final e in Directory(dir).list(recursive: true, followLinks: false)) {
        if (e is File && exts.contains(p.extension(e.path).toLowerCase())) {
          out.add(fromPath(e.path));
        }
      }
    } on FileSystemException {
      // unreadable subfolder: keep what was found
    }
    return out;
  }

  /// Metadata from file name: "Artist - Title.ext"; album = parent folder.
  static Song fromPath(String path) {
    final base = p.basenameWithoutExtension(path);
    var title = base;
    var artist = 'Unknown artist';
    final i = base.indexOf(' - ');
    if (i > 0) {
      artist = base.substring(0, i).trim();
      title = base.substring(i + 3).trim();
    }
    final folder = p.basename(p.dirname(path));
    return Song(
      path: path,
      title: title.isEmpty ? base : title,
      artist: artist,
      album: folder.isEmpty ? 'Unknown album' : folder,
    );
  }
}
