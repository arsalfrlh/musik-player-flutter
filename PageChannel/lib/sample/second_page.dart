import 'package:flutter/material.dart';

class SecondPage extends StatelessWidget {
  final Map data;

  const SecondPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Second Page")),
      body: Center(
        child: Text(
          "Data dari Kotlin:\n${data.toString()}",
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}