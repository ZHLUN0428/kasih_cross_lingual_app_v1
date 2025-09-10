import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoOutput extends StatefulWidget {
  final String url; // YouTube 影片網址

  const VideoOutput({super.key, required this.url});

  @override
  _VideoOutputState createState() => _VideoOutputState();
}

class _VideoOutputState extends State<VideoOutput> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _initController(widget.url);
  }

  void _initController(String url) {
    String? videoId = YoutubePlayer.convertUrlToId(url);
    if (videoId == null) {
      print("無法解析影片 ID: $url");
    }
    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? "",
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant VideoOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      String? newVideoId = YoutubePlayer.convertUrlToId(widget.url);
      if (newVideoId != null) {
        _controller.load(newVideoId); // 直接切換影片
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(
      controller: _controller,
      showVideoProgressIndicator: true,
    );
  }
}
