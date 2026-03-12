class PlaylistSong {
  final int id;
  final int songId;
  final int? createAt;

  PlaylistSong({required this.id, required this.songId, this.createAt});
  // factory PlaylistSong.fromMap(Map<String, dynamic> map) {
  //   return PlaylistSong(
  //     id: map['id'],
  //     songId: map['song_id'],
  //     createAt: map['created_at']
  //   );
  // }
}
