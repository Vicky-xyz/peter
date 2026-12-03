class Song {
  Song({
    required this.path,
    required this.title,
    required this.artist,
    required this.album,
    this.favorite = false,
    int? added,
  }) : added = added ?? DateTime.now().millisecondsSinceEpoch;

  final String path;
  final String title;
  final String artist;
  final String album;
  final int added;
  bool favorite;

  factory Song.fromMap(Map<String, Object?> m) => Song(
        path: m['path'] as String,
        title: m['title'] as String,
        artist: m['artist'] as String,
        album: m['album'] as String,
        favorite: (m['favorite'] as int? ?? 0) == 1,
        added: m['added'] as int?,
      );

  Map<String, Object?> toMap() => {
        'path': path,
        'title': title,
        'artist': artist,
        'album': album,
        'favorite': favorite ? 1 : 0,
        'added': added,
      };
}

class Playlist {
  Playlist(this.id, this.name);
  final int id;
  final String name;
}
