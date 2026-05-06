import 'package:flutter/material.dart';
import '../models/page_data.dart';

class DetailView extends StatelessWidget {
  final PageData pageData;

  const DetailView({
    super.key,
    required this.pageData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${pageData.title} ${pageData.pageNumber}"), backgroundColor: Colors.orange,),
      body: Center(
        child: Text(
          "${pageData.desc} ${pageData.pageNumber}",
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}