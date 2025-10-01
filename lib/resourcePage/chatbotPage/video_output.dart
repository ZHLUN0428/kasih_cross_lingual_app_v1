import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoOutput extends StatefulWidget {
  final String url; // YouTube 影片網址

  const VideoOutput({super.key, required this.url});

  @override
  _VideoOutputState createState() => _VideoOutputState();
}

class _VideoOutputState extends State<VideoOutput> {
  YoutubePlayerController? _controller;
  String? videoId;
  Key _playerKey = UniqueKey(); // 關鍵：強制重建整個 subtree

  @override
  void initState() {
    super.initState();
    _initController(widget.url);
  }

  void _initController(String url) {
    videoId = YoutubePlayer.convertUrlToId(url);
    if (videoId == null || videoId!.isEmpty) {
      _controller = null;
      print("無法解析影片 ID: $url");
      return;
    }
    // if (videoId == null) {
    //   print("無法解析影片 ID: $url");
    // }
    _controller = YoutubePlayerController(
      initialVideoId: videoId!,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  void _replaceController(String newVideoId) {
    // 先停掉舊的，避免續播
    try { _controller?.pause(); } catch (_) {}

    final old = _controller;

    final newController = YoutubePlayerController(
      initialVideoId: newVideoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );

    setState(() {
      videoId = newVideoId;
      _playerKey = UniqueKey();   // 讓 PlatformView/iframe 真的重建
      _controller = newController;
    });

    // 等畫面重建後再釋放舊 controller，避免競態
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old?.dispose();
    });
  }

  @override
  void didUpdateWidget(covariant VideoOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      final newId = YoutubePlayer.convertUrlToId(widget.url);
      if (newId != null && newId.isNotEmpty && newId != videoId) {
        _replaceController(newId);   // ← 不用 cue/load，直接換 controller
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || videoId == null || videoId!.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('無法載入影片')),
      );
    }
    return KeyedSubtree(                  // 整棵 subtree 強制重建
      key: _playerKey,
      child: YoutubePlayer(
        key: ValueKey(videoId),           // 內層再以 videoId 當 key
        controller: _controller!,
        showVideoProgressIndicator: true,
      ),
    );
  }
}
