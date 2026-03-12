import 'package:mymusik/database/database_helper.dart';
import 'package:mymusik/models/playlist.dart';
import 'package:mymusik/models/playlist_song.dart';
import 'package:mymusik/models/song.dart';

class DatabaseService {
  final databaseHelper = DatabaseHelper();

  //PLAYLIST
  Future<List<Playlist>> getAllPlaylist() async {
    final db = await databaseHelper.database;

    final result = await db.rawQuery('''
      SELECT 
        p.id as playlist_id,
        p.name as playlist_name,
        p.created_at as playlist_created_at,
        p.updated_at as playlist_updated_at,
        ps.id as playlist_song_id,
        ps.song_id as song_id,
        ps.created_at as playlist_song_created_at
      FROM playlists p
      LEFT JOIN playlist_songs ps
      ON p.id = ps.playlist_id
      ORDER BY p.created_at DESC
    ''');

    return _mapToPlaylist(result);
  }

  List<Playlist> _mapToPlaylist(List<Map<String, dynamic>> rows) {
    final Map<int, Playlist> playlistMap = {};

    for (var row in rows) {
      final playlistId = row['playlist_id'];

      if (!playlistMap.containsKey(playlistId)) {
        playlistMap[playlistId] = Playlist(
          id: playlistId,
          name: row['playlist_name'],
          createAt: row['playlist_created_at'],
          updateAt: row['playlist_updated_at'],
          playlistSong: [],
        );
      }

      // Kalau ada lagu (karena LEFT JOIN bisa null)
      if (row['playlist_song_id'] != null) {
        final song = PlaylistSong(
          id: row['playlist_song_id'],
          songId: row['song_id'],
          createAt: row['playlist_song_created_at'],
        );

        playlistMap[playlistId]!.playlistSong.add(song);
      }
    }

    return playlistMap.values.toList();
  }

  Future<Map<String, dynamic>> createPlaylist(String name)async{
    final db = await databaseHelper.database;

    try{
      final data = await db.insert("playlists",{
        "name": name,
        "created_at": DateTime.now().millisecondsSinceEpoch,
        "updated_at": DateTime.now().millisecondsSinceEpoch,
      });

      return{
        "success": true,
        "message": "$name PLaylist created successfully",
        "data": data
      };
    }catch(e){
      print(e);
      return{
        "success": false,
        "message": "$name Platlist failed to create"
      };
    }
  }

  Future<Map<String, dynamic>> deletePlaylist(int playlistId)async{
    final db = await databaseHelper.database;
    try{
      await db.delete("playlists", where: 'id = $playlistId');
      return{
        "success": true,
        "message": "Playlist has been deleted"
      };
    }catch(e){
      print(e);
      return{
        "success": false,
        "message": "Playlist failed to delete"
      };
    }
  }

  //PLAYLIST SONG
  Future<List<Song>> getAllSongFromplaylist(List<Song> songList, Playlist playlist)async{
    try{
      final List<int> songListId = playlist.playlistSong.map((item) => item.songId).toList();
      return(songList.where((song) => songListId.contains(song.id))).toList();
    }catch(e){
      print(e);
      throw Exception(e);
    }
  }

  Future<Map<String, dynamic>> addSongToPlaylist(int playlistId, int songId)async{
    final db = await databaseHelper.database;
    try{
      final data = await db.insert("playlist_songs", {
        "playlist_id": playlistId,
        "song_id": songId,
        "created_at": DateTime.now().millisecondsSinceEpoch
      });

      return{
        "success": true,
        "message": "Song successfully added to playlist",
        "data": data
      };
    }catch(e){
      print(e);
      return{
        "success": false,
        "message": "Song failed to be added to playlist"
      };
    }
  }

  Future<Map<String, dynamic>> deleteSongFromPlaylist(int playlistSongId)async{
    final db = await databaseHelper.database;
    try{
      await db.delete("playlist_songs", where: 'id = $playlistSongId');
      return{
        "success": true,
        "message": "Song successfully removed from playlist"
      };
    }catch(e){
      print(e);
      return{
        "success": false,
        "message": "Song failed to be removed from playlist"
      };
    }
  }
  
  //ANALITYC
  Future<void> updatePlayCount(int songId) async {
    final db = await databaseHelper.database;

    final existing = await db.query(
      'song_statistics',
      where: 'song_id = ?',
      whereArgs: [songId],
    );

    if (existing.isEmpty) {
      await db.insert('song_statistics', {
        'song_id': songId,
        'play_count': 1,
        'first_played': DateTime.now().millisecondsSinceEpoch,
        'last_played': DateTime.now().millisecondsSinceEpoch,
      });
    } else {
      await db.update(
        'song_statistics',
        {
          'play_count': (existing.first['play_count'] as int) + 1,
          'last_played': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'song_id = ?',
        whereArgs: [songId],
      );
    }
  }

  Future<int> playedCount()async{
    final db = await databaseHelper.database;
    final result = await db.rawQuery("SELECT SUM(play_count) as played_count FROM song_statistics");
    return (result.first['played_count'] != null) ? result.first['played_count'] as int : 0;
  }
}