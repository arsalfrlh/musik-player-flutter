import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mymusik/models/song.dart';
import 'package:mymusik/viewmodels/song_viewmodel.dart';
import 'package:provider/provider.dart';

//MINIPLAYER
class PlayerView extends StatelessWidget {
  const PlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MediaItem?>(
      stream: context
          .read<SongViewmodel>()
          .myMusicAudioHandler
          .mediaItem,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        return GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => FullPlayer(
                onClose: () => Navigator.pop(context),
              ),
            );
          },
          child: const _MiniPlayerContainer(),
        );
      },
    );
  }
}

class _MiniPlayerContainer extends StatelessWidget {
  const _MiniPlayerContainer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 95,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.shade600.withOpacity(.95),
            Colors.orange.shade400.withOpacity(.95),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade300.withOpacity(.5),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Row(
        children: [
          _MiniArtwork(),
          SizedBox(width: 14),
          Expanded(child: _MiniInfo()),
          SizedBox(width: 12),
          _MiniControlButton(),
        ],
      ),
    );
  }
}

class _MiniArtwork extends StatelessWidget {
  const _MiniArtwork();

  @override
  Widget build(BuildContext context) {
    final song =
        context.select<SongViewmodel, Song?>((vm) => vm.currentSong);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: song?.albumArtBytes != null
            ? Image.memory(
                song!.albumArtBytes!,
                width: 62,
                height: 62,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.low,
              )
            : const Icon(Icons.music_note, size: 62),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo();

  @override
  Widget build(BuildContext context) {
    final mediaStream =
        context.read<SongViewmodel>().myMusicAudioHandler.mediaItem;

    return StreamBuilder<MediaItem?>(
      stream: mediaStream,
      builder: (context, snapshot) {
        final media = snapshot.data;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              media?.title ?? "Unknown",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (media?.artist != null) ...[
              const SizedBox(height: 4),
              Text(
                media!.artist!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
            ],
            const SizedBox(height: 8),
            const _MiniProgress(),
          ],
        );
      },
    );
  }
}

class _MiniProgress extends StatelessWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SongViewmodel>();

    return StreamBuilder<Duration?>(
      stream: vm.player.durationStream,
      builder: (context, snapshot) {
        final duration = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: vm.player.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final progress = duration.inMilliseconds == 0
            ? 0.0
            : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                color: Colors.white,
                backgroundColor: Colors.white30,
              ),
            );
          },
        );
      },
    );
  }
}

class _MiniControlButton extends StatelessWidget {
  const _MiniControlButton();

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SongViewmodel>();

    return StreamBuilder<bool>(
      stream: vm.player.playingStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data ?? false;
        return IconButton(
          onPressed: () =>
              isPlaying ? vm.pause() : vm.play(),
          icon: Icon(
            isPlaying
                ? Icons.pause_circle_filled
                : Icons.play_circle_fill,
            color: Colors.white,
            size: 42,
          ),
        );
      },
    );
  }
}

//FULLPLAYER
class FullPlayer extends StatelessWidget {
  final VoidCallback onClose;

  const FullPlayer({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.95,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _PlayerHeader(onClose: onClose),
              const Expanded(child: _PlayerArtwork()),
              const _PlayerInfo(),
              const _PlayerProgress(),
              const _PlayerControls(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerHeader extends StatelessWidget {
  final VoidCallback onClose;
  const _PlayerHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _PlayerArtwork extends StatelessWidget {
  const _PlayerArtwork();

  @override
  Widget build(BuildContext context) {
    final song =
        context.select<SongViewmodel, Song?>((vm) => vm.currentSong);

    final size = MediaQuery.of(context).size.width * 0.75;

    return RepaintBoundary(
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: song?.albumArtBytes != null
              ? Image.memory(
                  song!.albumArtBytes!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.low,
                )
              : Container(
                  width: size,
                  height: size,
                  color: Colors.black26,
                  child: const Icon(
                    Icons.music_note,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

class _PlayerInfo extends StatelessWidget {
  const _PlayerInfo();

  @override
  Widget build(BuildContext context) {
    final media =
        context.watch<SongViewmodel>().myMusicAudioHandler.mediaItem;

    return StreamBuilder<MediaItem?>(
      stream: media,
      builder: (_, snapshot) {
        final item = snapshot.data;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                item?.title ?? "Unknown",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                item?.artist ?? "Unknown Artist",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayerProgress extends StatefulWidget {
  const _PlayerProgress();

  @override
  State<_PlayerProgress> createState() => _PlayerProgressState();
}

class _PlayerProgressState extends State<_PlayerProgress> {
  double? _dragValue;

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SongViewmodel>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: StreamBuilder<Duration?>(
        stream: vm.player.durationStream, 
        builder:(context, snapshot) {
          final duration = snapshot.data ?? Duration.zero;
          return StreamBuilder<Duration>(
            stream: vm.player.positionStream,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_format(position),
                          style: const TextStyle(color: Colors.white70)),
                      Text(_format(duration),
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                  Slider(
                    min: 0,
                    max: duration.inMilliseconds.toDouble(),
                    value: position.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble(),
                    activeColor: Colors.white,
                    inactiveColor: Colors.white38,
                    onChanged: (value) {
                      setState(() => _dragValue = value);
                    },
                    onChangeEnd: (value) {
                      vm.seek(Duration(milliseconds: value.toInt()));
                      _dragValue = null;
                    },
                  )
                ],
              );
            }
          );
        }
      )
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SongViewmodel>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: vm.skipToPrevious,
          icon: const Icon(Icons.skip_previous,
              size: 38, color: Colors.white),
        ),
        const SizedBox(width: 20),
        StreamBuilder<bool>(
          stream: vm.player.playingStream,
          builder: (context, snapshot) {
            final isPlaying = snapshot.data ?? false;
            return GestureDetector(
              onTap: () =>
                  isPlaying ? vm.pause() : vm.play(),
              child: Icon(
                isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle_fill,
                size: 70,
                color: Colors.white,
              ),
            );
          },
        ),
        const SizedBox(width: 20),
        IconButton(
          onPressed: vm.skipToNext,
          icon:
              const Icon(Icons.skip_next, size: 38, color: Colors.white),
        ),
      ],
    );
  }
}
