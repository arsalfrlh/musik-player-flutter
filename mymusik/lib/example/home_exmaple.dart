import 'dart:io';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mymusik/services/local_audio_query.dart';

class HomeExmaple extends StatefulWidget {
  const HomeExmaple({super.key});

  @override
  State<HomeExmaple> createState() => _HomeExmapleState();
}

class _HomeExmapleState extends State<HomeExmaple> {
  final AudioPlayer _player = AudioPlayer();

  List songs = [];

  @override
  void initState() {
    super.initState();
    loadSongs();
  }

  Future<void> loadSongs() async {
    final result = await LocalAudioQuery.getAllAudio();

    setState(() {
      songs = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Songs")),
      body: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return ListTile(
            leading: song['albumArt'] != null
            ? Image.network(
                song['albumArt'],
                width: 50,
                height: 50,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.music_note),
              )
            : const Icon(Icons.music_note),
            title: Text(song['title'] ?? 'Unknown'),
            subtitle: Text(song['artist'] ?? 'Unknown'),
            onTap: () async {
              print("ID: ${song['id']}");
              print("Title: ${song['title']}");
              print("Artist: ${song['artist']}");
              print("Album: ${song['album']}");
              print("Display Name: ${song['displayName']}");
              print("Durasi: ${song['duration']}");
              print("Size: ${song['size']}");
              print("Date Add: ${song['dateAdded']}");
              print("Uri: ${song['uri']}");
              print("Album Art: ${song['albumArt']}");
              try {
                final uri = song['uri'];

                if (uri == null) {
                  debugPrint("URI is null");
                  return;
                }

                await _player.stop();
                await _player.setAudioSource(
                  AudioSource.uri(Uri.parse(uri)),
                );
                await _player.play();
              } catch (e) {
                debugPrint("Play error: $e");
              }
            },
          );
        },
      ),
    );
  }
}
