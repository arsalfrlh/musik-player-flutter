import 'package:flutter/foundation.dart';
import 'package:mymusik/database/database_service.dart';
import 'package:mymusik/models/playlist.dart';
import 'package:mymusik/models/song.dart';

class PlaylistViewmodel extends ChangeNotifier {
  final databaseService = DatabaseService();
  bool isLoading = false;
  String? message;
  int? playListId;
  List<Playlist> playList = [];
  List<Song> playListSong = [];

  Future<void> getAllPlaylist() async {
    isLoading = true;
    playList = [];
    notifyListeners();
    playList = await databaseService.getAllPlaylist();
    isLoading = false;
    notifyListeners();
  }

  Future<bool> createPlaylist(String name) async {
    isLoading = true;
    message = null;
    playListId = null;
    notifyListeners();
    final response = await databaseService.createPlaylist(name);
    isLoading = false;
    message = response['message'];
    playListId = response['data'];
    notifyListeners();
    return (response['success'] as bool);
  }

  Future<bool> addSongToPlaylist(int playlistId, songId)async{
    isLoading = true;
    message = null;
    playListId = null;
    notifyListeners();
    final response = await databaseService.addSongToPlaylist(playlistId, songId);
    isLoading = false;
    message = response['message'];
    playListId = response['data'];
    notifyListeners();
    return(response['success'] as bool);
  }
}
