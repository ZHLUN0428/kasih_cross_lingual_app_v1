import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';
import 'translate_page.dart';
import 'widgets/translation_record_card.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/api/api_gateway_service.dart'; // ✅ 加入 import

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _player = AudioPlayer();
  final _api = ApiGatewayService(); // ✅ 建立 service 實例
  List<TranslationRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _records = await StorageService.load("history");
    setState(() {});
  }

  Future<void> _deleteRecord(int index) async {
    _records.removeAt(index);
    await StorageService.save("history", _records);
    setState(() {});
  }

  Future<void> _playTTS(String text, String? lang) async {
    if (text.isEmpty) return;
    final wav = await _api.textToSpeech(
      text: text,
      language: lang ?? "zh",
    );
    await _player.stop();
    await _player.play(BytesSource(wav));
  }

  @override
  Widget build(BuildContext context) {
    if (_records.isEmpty) {
      return Scaffold(
        appBar: buildAppBar(context, subtitle: "TRANS_HISTORY_TXT".tr()),
        body: Center(child: Text("NO_HISTORY".tr())),
      );
    }

    final reversedRecords = _records.reversed.toList();

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "TRANS_HISTORY_TXT".tr()),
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
