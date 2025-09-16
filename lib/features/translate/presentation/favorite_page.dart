import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'translate_page.dart';
import 'widgets/translation_record_card.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/api/api_gateway_service.dart'; // ✅ 加入 import

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final _player = AudioPlayer();
  final _api = ApiGatewayService(); // ✅ 建立 service 實例
  List<TranslationRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _records = await StorageService.load("favorites");
    setState(() {});
  }

  Future<void> _deleteRecord(int index) async {
    _records.removeAt(index);
    await StorageService.save("favorites", _records);
    setState(() {});
  }

  Future<void> _playTTS(String text, String? lang) async {
    if (text.isEmpty) return;
    final wav = await _api.textToSpeech(
      text: text,
      language: lang ?? "zh", // 預設中文
    );
    await _player.stop();
    await _player.play(BytesSource(wav));
  }

  @override
  Widget build(BuildContext context) {
    if (_records.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("FAVORITES".tr())),
        body: Center(child: Text("NO_FAVORITES".tr())),
      );
    }

    final reversedRecords = _records.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.red,
        elevation: 0,
        title: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 26),
              child: Image.asset(
                "assets/backgrounds/KasihLogo.png",
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "TRANS_FAVORITE_APPBAR".tr(), // 副標題：語言
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: ListView.builder(
        itemCount: reversedRecords.length,
        itemBuilder: (_, i) {
          final r = reversedRecords[i];
          return TranslationRecordCard(
            record: r,
            onPlay: () => _playTTS(r.translatedText, r.dstLang),
            onDelete: () => _deleteRecord(_records.length - 1 - i),
          );
        },
      ),
    );
  }
}
