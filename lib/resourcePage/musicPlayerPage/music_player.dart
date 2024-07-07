import 'package:flutter/material.dart';

class MusicPlayer extends StatefulWidget {
  final dynamic currentPage; 
  const MusicPlayer({Key? key, required this.currentPage}) : super(key: key);

  @override
  _MusicPlayerState createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Music Player UI goes here',
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
