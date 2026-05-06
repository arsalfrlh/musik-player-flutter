import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:toko/models/page_data.dart';
import 'package:toko/services/native_bridge_service.dart';

class NavigationViewmodel extends ChangeNotifier {
  final _bridgeService = NativeBridgeService();

  PageData? currentPageData;
  String? action;

  StreamSubscription? _subscription;

  void initListener(){
    _subscription = _bridgeService.eventStream.listen((event){ //flutter listen ke channel dari kotlin dan akan menerima data2 event dari kotlin (EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL))
      print("Data event dari kotlin: $event");
      action = event['action'];

      if(event['data'] != null){
        currentPageData = PageData.fromMap(Map.from(event['data']));
      }

      notifyListeners();
    });
  }

  Future<void> requestPage(String type)async{
    await _bridgeService.requestPage(type);
  }

  void clearAction(){
    action = null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
