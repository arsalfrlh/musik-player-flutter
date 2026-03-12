import 'package:mymusik/models/playlist_song.dart';

class Playlist {
  final int id;
  final String name;
  final int? createAt;
  final int? updateAt;
  final List<PlaylistSong> playlistSong;

  Playlist({required this.id, required this.name, this.createAt, this.updateAt, required this.playlistSong});
  factory Playlist.fromMap(Map<String, dynamic> map){
    return Playlist(
      id: map['id'],
      name: map['name'],
      createAt: map['created_at'],
      updateAt: map['updated_at'],
      playlistSong: map['playlist_song']
    );
  }
}
