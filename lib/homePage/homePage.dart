import 'package:flutter/material.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}









// 這個 widget 讓別人知道還在製作
class UnderConstructionWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "Under Construction",
        style: TextStyle(
          fontSize: 24.0, // 自定义字体大小
          fontWeight: FontWeight.bold, // 自定义字体粗细
          color: Colors.red, // 自定义文本颜色
        ),
      ),
    );
  }
}
