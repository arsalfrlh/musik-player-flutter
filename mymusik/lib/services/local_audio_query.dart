import 'dart:math';

import 'package:flutter/services.dart';

class LocalAudioQuery {
  static const MethodChannel _channel = MethodChannel('local_audio_query');

  static Future<List<dynamic>> getAllAudio() async {
    final List<dynamic> result = await _channel.invokeMethod('getAllAudio');
    return result;
  }
  
  // static Future<List<dynamic>> getAllAudioShuffle() async {
  //   final List<dynamic> result =
  //       await _channel.invokeMethod('getAllAudio');

  //   if (result.isEmpty) return [];

  //   final random = Random();
  //   final selectedIndexes = <int>{};

  //   final target = result.length < 10 ? result.length : 10;

  //   while (selectedIndexes.length < target) {
  //     selectedIndexes.add(random.nextInt(result.length));
  //   }

  //   return selectedIndexes.map((i) => result[i]).toList();
  // }

  // Tambahkan ini
  // static Future<Uint8List?> getAlbumArt(String uri) async {
  //   try {
  //     final Uint8List? bytes = await _channel.invokeMethod('getAlbumArt', {'uri': uri});
  //     return bytes;
  //   } catch (e) {
  //     print("Error getAlbumArt: $e");
  //     return null;
  //   }
  // }
}