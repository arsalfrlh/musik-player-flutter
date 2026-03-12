import 'package:flutter/services.dart';

class LocalAudioQueryExmaple {
  static const MethodChannel _channel =
      MethodChannel('local_audio_query');

  static Future<List<dynamic>> getAllAudio() async {
    final List<dynamic> result =
        await _channel.invokeMethod('getAllAudio');
    return result;
  }
}