import 'package:mymusik/models/song.dart';
import 'package:mymusik/services/local_audio_query.dart';

class LocalAudioService {

  Future<List<Song>> loadSongFromLocal() async {
    try {
      final songLocal = await LocalAudioQuery.getAllAudio();
      final songs = songLocal;
      print("ID: ${songs.first['id']}");
      print("Title: ${songs.first['title']}");
      print("Artist: ${songs.first['artist']}");
      print("Album: ${songs.first['album']}");
      print("Display Name: ${songs.first['displayName']}");
      print("Durasi: ${songs.first['duration']}");
      print("Size: ${songs.first['size']}");
      print("Date Add: ${songs.first['dateAdded']}");
      print("Uri: ${songs.first['uri']}");
      print("Album Art: ${songs.first['albumArt']}");
      print("Album Art Byte: ${songs.first['albumArtBytes']}");
      return (songLocal.map((item) => Song.fromLocal(Map.from(item)))).toList();
    } catch (e) {
      print(e);
      throw Exception(e);
    }
  }

  //  Future<List<Song>> loadSongFromLocalShuffle() async {
  //   try {
  //     final songLocal = await LocalAudioQuery.getAllAudioShuffle();
  //     return songLocal.map((item) => Song.fromLocal(Map.from(item))).toList();
  //   } catch (e) {
  //     print(e);
  //     throw Exception(e);
  //   }
  // }
}
