import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toko/sample/second_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  static const methodChannel = MethodChannel('page/channel'); //nama channel untuk kirim request data (atau terima request) dari flutter ke kotlin
  static const eventChannel = EventChannel('page/event'); //nama channel event untuk streaming dari kotlin

  StreamSubscription? _subscription;

  @override
  void initState() { //di initstate tambahkan listener
    super.initState();
    listenFromKotlin();
  }

  void listenFromKotlin() {
    _subscription = eventChannel.receiveBroadcastStream().listen((event) { //listen ke channel event dari kotlin| seperti subscribe channel di laravel reverb
      print("Event dari Kotlin: $event");

      if (event['action'] == 'changePage') { //jika menerima event changePage dari event kotlin akan pindah halaman
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SecondPage(data: event['data']),
          ),
        );
      }
    });
  }

  Future<void> sendToKotlin(String type) async { //kirim dengan invoke channel ke kotlin
    try {
      await methodChannel.invokeMethod('requestData', { //nama event untuk broadcast ke kotlin
        "type": type //flutter akan kirim data Map<String, String>
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("Flutter Home")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => sendToKotlin("page1"), //saat ingin pindah halaman kirim trigger event ke kotlin dgn function di atas
                child: const Text("Go Page 1"),
              ),
              ElevatedButton(
                onPressed: () => sendToKotlin("page2"),
                child: const Text("Go Page 2"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}