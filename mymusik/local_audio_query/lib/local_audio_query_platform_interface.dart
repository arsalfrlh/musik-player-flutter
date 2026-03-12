import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'local_audio_query_method_channel.dart';

abstract class LocalAudioQueryPlatform extends PlatformInterface {
  /// Constructs a LocalAudioQueryPlatform.
  LocalAudioQueryPlatform() : super(token: _token);

  static final Object _token = Object();

  static LocalAudioQueryPlatform _instance = MethodChannelLocalAudioQuery();

  /// The default instance of [LocalAudioQueryPlatform] to use.
  ///
  /// Defaults to [MethodChannelLocalAudioQuery].
  static LocalAudioQueryPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [LocalAudioQueryPlatform] when
  /// they register themselves.
  static set instance(LocalAudioQueryPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
