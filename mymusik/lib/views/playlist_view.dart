import 'package:audio_service/audio_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:mymusik/models/playlist.dart';
import 'package:mymusik/viewmodels/playlist_viewmodel.dart';
import 'package:mymusik/viewmodels/song_viewmodel.dart';
import 'package:mymusik/views/player_view.dart';
import 'package:provider/provider.dart';

class PlaylistView extends StatefulWidget {
  const PlaylistView({super.key});

  @override
  State<PlaylistView> createState() => _PlaylistViewState();
}

class _PlaylistViewState extends State<PlaylistView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<PlaylistViewmodel>().getAllPlaylist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.select<PlaylistViewmodel, bool>((vm) => vm.isLoading);

    final playlists =
        context.select<PlaylistViewmodel, List<Playlist>>(
            (vm) => vm.playList);

    final songViewmodel = Provider.of<SongViewmodel>(context);

    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: Column(
        children: [
          const _PlaylistHeader(),
          Expanded(
            child: RefreshIndicator(
              color: Colors.orange,
              onRefresh: () =>
                  context.read<PlaylistViewmodel>().getAllPlaylist(),
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.orange,
                      ),
                    )
                  : playlists.isEmpty
                      ? const _EmptyPlaylist()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          itemCount: playlists.length,
                          itemBuilder: (context, index) {
                            final playlist = playlists[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: PlaylistCard(
                                key: ValueKey(playlist.id),
                                playlist: playlist,
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
      bottomSheet: StreamBuilder<MediaItem?>(
        stream: songViewmodel.myMusicAudioHandler.mediaItem,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          return const PlayerView();
        },
      ),
    );
  }
}

class _PlaylistHeader extends StatelessWidget {
  const _PlaylistHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.shade700,
            Colors.orange.shade400,
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade300.withOpacity(.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: const SafeArea(
        child: Center(
          child: Text(
            "Daftar Playlist",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: .5,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPlaylist extends StatelessWidget {
  const _EmptyPlaylist();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.queue_music_rounded,
              size: 70, color: Colors.orange.shade300),
          const SizedBox(height: 16),
          Text(
            "Belum ada playlist",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.orange.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

class PlaylistCard extends StatelessWidget {
  const PlaylistCard({
    super.key,
    required this.playlist,
  });

  final Playlist playlist;

  void _delete(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: "Delete Playlist",
      desc: "Are you sure want to delete this playlist?",
      btnOkColor: Colors.orange,
      btnOkOnPress: () async {
        // implement delete
      },
      btnCancelOnPress: () {},
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        // navigate
      },
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange.shade100,
              Colors.orange.shade50,
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.shade200.withOpacity(.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            _PlaylistIcon(),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    playlist.name,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${playlist.playlistSong.length} Song",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            ),
            _DeleteButton(onTap: () => _delete(context)),
          ],
        ),
      ),
    );
  }
}

class _PlaylistIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.shade700,
            Colors.orange.shade400,
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade300.withOpacity(.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.queue_music_rounded,
        size: 30,
        color: Colors.white,
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          Icons.delete_outline,
          color: Colors.red.shade400,
          size: 24,
        ),
      ),
    );
  }
}
