import 'package:flutter/services.dart';

class NativeBridgeService {
  static const _methodChannel = MethodChannel("page/channel"); //channel
  static const _eventChannel = EventChannel("page/event"); //event dari channel

  Stream<dynamic> get eventStream{
    return _eventChannel.receiveBroadcastStream();
  }

  Future<void> requestPage(String type)async{ //function request pindah halaman
    await _methodChannel.invokeMethod('requestData',{ //kirim data event dari flutter ke kotlin (MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL))
      "type": type
    });
  }
}
