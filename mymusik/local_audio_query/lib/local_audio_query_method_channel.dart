import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'local_audio_query_platform_interface.dart';

/// An implementation of [LocalAudioQueryPlatform] that uses method channels.
class MethodChannelLocalAudioQuery extends LocalAudioQueryPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('local_audio_query');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
