import 'package:flutter/material.dart';

class ResourcePage extends StatelessWidget {
  const ResourcePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("資源")),
      body: const Center(
        child: Text(
          "這是資源索引頁",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
