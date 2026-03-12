import 'dart:math';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mymusik/database/database_service.dart';
import 'package:mymusik/models/song.dart';
import 'package:mymusik/main.dart';
import 'package:mymusik/services/local_audio_service.dart';
import 'package:mymusik/services/music_audio_handler.dart';

class SongViewmodel extends ChangeNotifier {
  final LocalAudioService localService = LocalAudioService();
  final DatabaseService databaseService = DatabaseService();
  bool isLoading = false;
  List<Song> songList = [];
  List<Song> recentlyPlayed = [];
  List<Song> allSongList = [];
  Duration duration = Duration.zero;
  Duration position = Duration.zero;
  bool isPlaying = false;
  Song? currentSong;
  final MusicAudioHandler _musicAudioHandler = musicAudioHandler;

  SongViewmodel() {
    // _musicAudioHandler.player.positionStream.listen((p) {
    //   position = p;
    //   notifyListeners();
    // });
    // _musicAudioHandler.player.durationStream.listen((d) {
    //   duration = d ?? Duration.zero;
    //   notifyListeners();
    // });
    // _musicAudioHandler.playbackState.stream.listen((pl) {
    //   isPlaying = pl.playing;
    //   notifyListeners();
    // });
  }
  
  AudioPlayer get player => _musicAudioHandler.player;

  Future<void> localHomeSong() async {
    isLoading = true;
    songList = [];
    duration = Duration.zero;
    position = Duration.zero;
    isPlaying = false;
    notifyListeners();
    allSongList = await localService.loadSongFromLocal();

    if (allSongList.isEmpty) songList = [];
    final random = Random();
    final selectedIndexes = <int>{};
    final target = allSongList.length < 10 ? allSongList.length : 10;
    while (selectedIndexes.length < target) {
      selectedIndexes.add(random.nextInt(allSongList.length));
    }
    songList = selectedIndexes.map((i) => allSongList[i]).toList();

    isLoading = false;
    notifyListeners();
  }

  MusicAudioHandler get myMusicAudioHandler => _musicAudioHandler;

  Future<void> play() => _musicAudioHandler.play();
  Future<void> pause() => _musicAudioHandler.pause();
  Future<void> seek(Duration value) => _musicAudioHandler.seekPosition(value);
  Future<void> skipToNext() => _musicAudioHandler.skipToNext();
  Future<void> skipToPrevious() => _musicAudioHandler.skipToPrevious();

  Future<void> setPlaylist(songList)async {
   await _musicAudioHandler.setPlaylist(songList); 
  }

  Future<void> playAt(int index, Song song)async{
    _musicAudioHandler.playAt(index);
    recentlyPlayed.removeWhere((s) => s.id == song.id);
    recentlyPlayed.insert(0, song);
    currentSong = song;
    if (recentlyPlayed.length > 10) recentlyPlayed.removeLast();
    databaseService.updatePlayCount(song.id);
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
    _musicAudioHandler.player.dispose();
  }
}
