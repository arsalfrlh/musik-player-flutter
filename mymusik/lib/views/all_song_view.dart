import 'package:audio_service/audio_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:mymusik/models/song.dart';
import 'package:mymusik/viewmodels/playlist_viewmodel.dart';
import 'package:mymusik/viewmodels/song_viewmodel.dart';
import 'package:mymusik/views/player_view.dart';
import 'package:provider/provider.dart';

class AllSongView extends StatefulWidget {
  const AllSongView({super.key});

  @override
  State<AllSongView> createState() => _AllSongViewState();
}

class _AllSongViewState extends State<AllSongView> {
  final nmPlaylistController = TextEditingController();

  void addPlaylist(BuildContext context, Song song) async {
    final playlistViewmodel = Provider.of<PlaylistViewmodel>(context);

    const blueBird = Color(0xFF0077C8);
    const blueBirdLight = Color(0xFFE3F2FD);

    // Loading pertama
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    await playlistViewmodel.getAllPlaylist();
    Navigator.of(context, rootNavigator: true).pop();

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.bottomSlide,
      width: MediaQuery.of(context).size.width * 1.50,
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: blueBird,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Tambah ke Playlist",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Pilih playlist atau buat playlist baru",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // INPUT BUAT PLAYLIST BARU
            TextField(
              controller: nmPlaylistController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.playlist_add, color: blueBird),
                labelText: "Nama Playlist Baru",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: blueBird, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // TOMBOL BUAT PLAYLIST
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: blueBird,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  if (nmPlaylistController.text.isEmpty) return;

                  await playlistViewmodel.createPlaylist(nmPlaylistController.text);
                  final response = await playlistViewmodel.addSongToPlaylist(playlistViewmodel.playListId!, song.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(response
                          ? "${playlistViewmodel.message}"
                          : "${playlistViewmodel.message}"),
                      backgroundColor: response ? Colors.green : Colors.red,
                    ),
                  );

                  if (response) Navigator.pop(context);
                },
                child: const Text(
                  "Buat Playlist",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // LIST PLAYLIST
            SizedBox(
              height: 350,
              child: ListView.builder(
                itemCount: playlistViewmodel.playList.length,
                itemBuilder: (context, index) {
                  final p = playlistViewmodel.playList[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: blueBirdLight,
                        child: const Icon(
                          Icons.music_note,
                          color: blueBird,
                        ),
                      ),
                      title: Text(
                        p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text("${p.playlistSong} Musik"),
                      onTap: () async {
                        final response = await playlistViewmodel.addSongToPlaylist(p.id, song.id);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${playlistViewmodel.message}"),
                            backgroundColor:
                                response ? Colors.green : Colors.red,
                          ),
                        );

                        if (response) Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    final songViewmodel = Provider.of<SongViewmodel>(context);
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: RefreshIndicator(
        color: Colors.blue,
        onRefresh: () async => await songViewmodel.localHomeSong(),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildAllSongsHeader()),
              SliverToBoxAdapter(child: const SizedBox(height: 8)),
              SliverToBoxAdapter(child: _buildPopularList()),
              SliverToBoxAdapter(child: const SizedBox(height: 120)),
            ],
          ),
        ),
      ),
      // mini player
      bottomSheet: StreamBuilder<MediaItem?>(
        stream: songViewmodel.myMusicAudioHandler.mediaItem,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          return const PlayerView();
        },
      ),
    );
  }

  Widget _buildAllSongsHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF005CAB), // dark blue
            Color(0xFF2A7FD1), // light blue
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF005CAB).withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // ICON
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.library_music_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),

          const SizedBox(width: 14),

          // TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Semua Lagu",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Temukan dan putar lagu favoritmu",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // ACTION BUTTON
          InkWell(
            onTap: (){
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white30),
              ),
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularList() {
    final songViewmodel = Provider.of<SongViewmodel>(context);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: songViewmodel.allSongList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final s = songViewmodel.allSongList[index];

        return RepaintBoundary(
          child: GestureDetector(
            onTap: () async {
              await songViewmodel.setPlaylist(songViewmodel.allSongList);
              await songViewmodel.playAt(index, s);
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFEAF4FD),
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14005CAB), // opacity kecil (hemat GPU)
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [

                  /// COVER
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: s.albumArtBytes != null
                        ? Image.memory(
                            s.albumArtBytes!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          )
                        : Container(
                            width: 70,
                            height: 70,
                            color: const Color(0xFFE3F1FB),
                            child: const Icon(Icons.music_note),
                          ),
                  ),

                  const SizedBox(width: 12),

                  /// INFO
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        /// TITLE
                        Text(
                          s.title ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        /// ARTIST + PLAY + DURATION
                        Row(
                          children: [

                            /// ARTIST BADGE (Flexible supaya tidak overflow)
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A7FD1)
                                      .withOpacity(0.12),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  s.artist ?? "Unknown",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF005CAB),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            /// MINI PLAY ICON (lebih ringan dari IconButton)
                            InkResponse(
                              radius: 16,
                              onTap: () => addPlaylist(context, s),
                              child: const Icon(
                                Icons.play_arrow,
                                size: 16,
                                color: Color(0xFF005CAB),
                              ),
                            ),

                            const SizedBox(width: 8),

                            const Icon(Icons.timer,
                                size: 13,
                                color: Color(0xFF005CAB)),

                            const SizedBox(width: 4),

                            Text(
                              formatDuration(s.duration),
                              style: const TextStyle(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  /// MAIN PLAY BUTTON (Gradient tetap ada tapi ringan)
                  InkWell(
                    onTap: () async {
                      await songViewmodel
                          .setPlaylist(songViewmodel.allSongList);
                      await songViewmodel.playAt(index, s);
                    },
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF2A7FD1),
                            Color(0xFF005CAB),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String formatDuration(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }
}
