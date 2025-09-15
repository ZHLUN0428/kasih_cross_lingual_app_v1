import 'package:flutter/material.dart';

class TranslatePage extends StatelessWidget {
  const TranslatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("翻譯")),
      body: const Center(
        child: Text(
          "這是翻譯頁面",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
