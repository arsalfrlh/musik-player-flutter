import 'package:flutter_test/flutter_test.dart';
import 'package:local_audio_query/local_audio_query.dart';
import 'package:local_audio_query/local_audio_query_platform_interface.dart';
import 'package:local_audio_query/local_audio_query_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockLocalAudioQueryPlatform
    with MockPlatformInterfaceMixin
    implements LocalAudioQueryPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final LocalAudioQueryPlatform initialPlatform = LocalAudioQueryPlatform.instance;

  test('$MethodChannelLocalAudioQuery is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelLocalAudioQuery>());
  });

  test('getPlatformVersion', () async {
    LocalAudioQuery localAudioQueryPlugin = LocalAudioQuery();
    MockLocalAudioQueryPlatform fakePlatform = MockLocalAudioQueryPlatform();
    LocalAudioQueryPlatform.instance = fakePlatform;

    expect(await localAudioQueryPlugin.getPlatformVersion(), '42');
  });
}
