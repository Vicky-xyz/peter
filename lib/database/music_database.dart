import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/song.dart';

class MusicDatabase {
  static Future<Database>? _opening;
  static Future<Database> get _db => _opening ??= _open();

  static Future<Database> _open() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return openDatabase(
      p.join(dir.path, 'peter.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''CREATE TABLE songs(
          path TEXT PRIMARY KEY, title TEXT NOT NULL, artist TEXT NOT NULL,
          album TEXT NOT NULL, favorite INTEGER NOT NULL DEFAULT 0, added INTEGER NOT NULL)''');
        await db.execute(
            'CREATE TABLE playlists(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)');
        await db.execute('''CREATE TABLE playlist_songs(
          playlist_id INTEGER NOT NULL, path TEXT NOT NULL, PRIMARY KEY(playlist_id, path))''');
        await db.execute(
            'CREATE TABLE prefs(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      },
    );
  }

  static Future<List<Song>> songs() async {
    final db = await _db;
    final rows = await db.query('songs', orderBy: 'title COLLATE NOCASE');
    return rows.map(Song.fromMap).toList();
  }

  static Future<void> insertSongs(List<Song> list) async {
    final db = await _db;
    final b = db.batch();
    for (final s in list) {
      b.insert('songs', s.toMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await b.commit(noResult: true);
  }

  static Future<void> setFavorite(String path, bool v) async {
    final db = await _db;
    await db.update('songs', {'favorite': v ? 1 : 0},
        where: 'path = ?', whereArgs: [path]);
  }

  static Future<void> deleteSong(String path) async {
    final db = await _db;
    await db.delete('songs', where: 'path = ?', whereArgs: [path]);
    await db.delete('playlist_songs', where: 'path = ?', whereArgs: [path]);
  }

  static Future<void> clearSongs() async {
    final db = await _db;
    await db.delete('songs');
    await db.delete('playlist_songs');
  }

  static Future<List<Playlist>> playlists() async {
    final db = await _db;
    final rows = await db.query('playlists', orderBy: 'name COLLATE NOCASE');
    return rows.map((r) => Playlist(r['id'] as int, r['name'] as String)).toList();
  }

  static Future<int> createPlaylist(String name) async {
    final db = await _db;
    return db.insert('playlists', {'name': name});
  }

  static Future<void> deletePlaylist(int id) async {
    final db = await _db;
    await db.delete('playlists', where: 'id = ?', whereArgs: [id]);
    await db.delete('playlist_songs', where: 'playlist_id = ?', whereArgs: [id]);
  }

  static Future<void> addToPlaylist(int id, String path) async {
    final db = await _db;
    await db.insert('playlist_songs', {'playlist_id': id, 'path': path},
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> removeFromPlaylist(int id, String path) async {
    final db = await _db;
    await db.delete('playlist_songs',
        where: 'playlist_id = ? AND path = ?', whereArgs: [id, path]);
  }

  static Future<List<Song>> playlistSongs(int id) async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT s.* FROM songs s JOIN playlist_songs ps ON ps.path = s.path '
        'WHERE ps.playlist_id = ? ORDER BY s.title COLLATE NOCASE',
        [id]);
    return rows.map(Song.fromMap).toList();
  }

  static Future<String?> pref(String key) async {
    final db = await _db;
    final r = await db.query('prefs', where: 'key = ?', whereArgs: [key]);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  static Future<void> setPref(String key, String value) async {
    final db = await _db;
    await db.insert('prefs', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
