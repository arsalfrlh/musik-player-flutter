import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> storagePermission() async {
    if (await Permission.storage.isDenied) {
      await Permission.storage.request();
    }
  }

  static Future<void> audioPermission() async {
    if (await Permission.audio.isDenied) {
      await Permission.audio.request();
    }
  }

  static Future<void> notifyPermission() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }
}
