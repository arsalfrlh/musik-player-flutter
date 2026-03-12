import 'package:flutter/material.dart';
import 'package:mymusik/services/music_audio_handler.dart';
import 'package:mymusik/services/permission_service.dart';
import 'package:mymusik/viewmodels/playlist_viewmodel.dart';
import 'package:mymusik/viewmodels/song_viewmodel.dart';
import 'package:mymusik/viewmodels/user_viewmodel.dart';
import 'package:mymusik/views/footer_view.dart';
import 'package:mymusik/views/register_view.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

//buat projek plugin dgn command ini "flutter create --template=plugin --platforms=android local_audio_query"
//buka folder local_audio_query
//dibagian ini local_audio_query/android/src/main/kotlin/com/example/local_audio_query/LocalAudioQueryPlugin.kt buat pluginnya untuk membaca semua file audio
//setelah itu ubah konfigurasi di local_audio_query/pubspec.yaml
//dibagian projek utama android/src/main/AndroidManifest.xml tambahkan konfigurasi tambahan
//dibagian projek utama pada pubspec.yaml tambahkan konfigurasi pluginnya
//lalu buat services/local_audio_query.dart untuk mengambil semua musik
//lalu jalankan flutter clean dan flutter pub get
//dan lihat example untuk menggunakannya

late MusicAudioHandler musicAudioHandler;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  musicAudioHandler = await MusicAudioHandler.initAudioService();
  await PermissionService.storagePermission();
  await PermissionService.audioPermission();
  await PermissionService.notifyPermission();

  final key = await SharedPreferences.getInstance();
  final isFirsLaunch = key.getBool("is_first_launch") ?? false;

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SongViewmodel()),
      ChangeNotifierProvider(create: (_) => PlaylistViewmodel()),
      ChangeNotifierProvider(create: (_) => UserViewmodel())
    ],
    child: MyApp(isFirsLaunch: isFirsLaunch,),
    )
  );
}

class MyApp extends StatelessWidget {
  MyApp({required this.isFirsLaunch});
  bool isFirsLaunch;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "MyMusic Player",
      home: !isFirsLaunch ? RegisterView() : FooterView(),
    );
  }
}
