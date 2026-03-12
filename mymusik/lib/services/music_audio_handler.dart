import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mymusik/models/song.dart';

class MusicAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {

  final AudioPlayer _player = AudioPlayer();

  MusicAudioHandler() {
    _player.playbackEventStream
        .map(_transformEvent)
        .pipe(playbackState);

    _player.currentIndexStream.listen((index) {
      if (index != null && queue.value.isNotEmpty) {
        mediaItem.add(queue.value[index]);
      }
    });
  }

  static Future<MusicAudioHandler> initAudioService()async{
    return await AudioService.init( //isi langsung initialize service dengan MusicAudioHandler
      builder: () => MusicAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.mymusicplayer.music', //nama channel
        androidNotificationChannelName: 'Music Player',
        androidNotificationOngoing: true,
      ),
    );
  }

  // ================= PLAYBACK STATE =================
  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      androidCompactActionIndices: const [0, 1, 2],
      processingState:
          AudioProcessingState.values[_player.processingState.index],
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    );
  }

  // ================= SET PLAYLIST =================
  Future<void> setPlaylist(List<Song> songs) async {
    final mediaItems = songs.map((song) {
      return MediaItem(
        id: song.uri,
        title: song.title ?? "Unknown",
        artist: song.artist,
        artUri: song.albumArt != null ? Uri.parse(song.albumArt!) : null,
        duration: Duration(milliseconds: song.duration),
      );
    }).toList();

    queue.add(mediaItems);

    final audioSource = ConcatenatingAudioSource(
      children: mediaItems.map((item) {
        return AudioSource.uri(
          Uri.parse(item.id),
          tag: item, // 🔥 WAJIB
        );
      }).toList(),
    );

    await _player.setAudioSource(audioSource);
  }

  AudioPlayer get player => _player;

  // ================= CONTROL =================
  @override
  Future<void> playAt(int index) async {
    await _player.seek(Duration.zero, index: index);
    await _player.play();
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> seekPosition(Duration position) => _player.seek(position);
}