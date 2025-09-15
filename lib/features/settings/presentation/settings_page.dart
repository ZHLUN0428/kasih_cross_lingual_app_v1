import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("設定")),
      body: const Center(
        child: Text(
          "這是設定頁 (語言、關於我們、隱私權...)",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
