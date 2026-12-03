/// Scans the device for audio files and turns them into [Song] objects.
///
/// Uses [file_picker] to let the user choose files or a folder.
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../models/song.dart';

class MusicScanner {
  static const _audioExtensions = {
    '.mp3', '.wav', '.m4a', '.aac', '.ogg', '.flac', '.wma',
  };

  /// Let the user pick one or more audio files.
  static Future<List<Song>> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) return <Song>[];

    return result.files.map((file) {
      final path = file.path ?? '';
      return Song(
        id: path.isNotEmpty ? path : file.name,
        title: file.name,
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        path: path,
        addedAt: DateTime.now(),
      );
    }).toList();
  }

  /// Let the user pick a folder and recursively collect audio files.
  static Future<List<Song>> pickFolder() async {
    final selected = await FilePicker.platform.getDirectoryPath();
    if (selected == null) return <Song>[];

    final directory = Directory(selected);
    final files = <FileSystemEntity>[];
    try {
      await for (final entity
          in directory.list(recursive: true, followLinks: false)) {
        if (entity is File && _audioExtensions.contains(
          entity.path.extension.toLowerCase(),
        )) {
          files.add(entity);
        }
      }
    } catch (e) {
      // Folder access denied or unreadable — return what we have.
    }

    files.sort((a, b) => a.path.compareTo(b.path));

    return files.map((file) {
      return Song(
        id: file.path,
        title: file.basename,
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        path: file.path,
        addedAt: DateTime.now(),
      );
    }).toList();
  }
}
