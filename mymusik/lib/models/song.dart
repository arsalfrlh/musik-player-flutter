import 'dart:typed_data';

class Song {
  final int id;
  final String? title;
  final String? artist;
  final String? album;
  final String? displayName;
  final int duration;
  final int size;
  final int createAt;
  final String uri;
  final String? albumArt;
  final Uint8List? albumArtBytes; // <-- gunakan bytes langsung

  Song(
      {required this.id,
      required this.artist,
      required this.title,
      required this.album,
      required this.displayName,
      required this.duration,
      required this.size,
      required this.createAt,
      required this.uri,
      this.albumArt,
      required this.albumArtBytes});

  factory Song.fromLocal(Map<String, dynamic> local) {
    return Song(
      id: local['id'],
      title: local['title'],
      artist: local['artist'],
      album: local['album'],
      displayName: local['displayName'],
      duration: local['duration'] ?? 0,
      size: local['size'] ?? 0,
      createAt: local['dateAdded'] ?? 0,
      uri: local['uri'] ?? "",
      albumArt: local['albumArt'],
      albumArtBytes: local['albumArtBytes']
    );
  }
}
