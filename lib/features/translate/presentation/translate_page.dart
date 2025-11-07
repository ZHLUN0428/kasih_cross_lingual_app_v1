// lib/features/translate/presentation/translate_page.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:record/record.dart';

import '../../../core/api/api_gateway_service.dart';
import 'history_page.dart';
import 'favorite_page.dart';

/// 翻譯紀錄模型
class TranslationRecord {
  final String sourceText;
  final String translatedText;
  final String? audioPath;
  final String? srcLang; // 來源語言（可為 null）
  final String? dstLang; // 目標語言（可為 null）
  final DateTime timestamp;

  TranslationRecord({
    required this.sourceText,
    required this.translatedText,
    this.audioPath,
    this.srcLang,
    this.dstLang,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    final map = {
      'sourceText': sourceText,
      'translatedText': translatedText,
      'audioPath': audioPath,
      'timestamp': timestamp.toIso8601String(),
    };
    if (srcLang != null && srcLang!.isNotEmpty) map['srcLang'] = srcLang;
    if (dstLang != null && dstLang!.isNotEmpty) map['dstLang'] = dstLang;
    return map;
  }

  factory TranslationRecord.fromJson(Map<String, dynamic> json) {
    return TranslationRecord(
      sourceText: json['sourceText'],
      translatedText: json['translatedText'],
      audioPath: json['audioPath'],
      srcLang: json['srcLang'],
      dstLang: json['dstLang'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

/// 簡易儲存服務
class StorageService {
  static Future<String> _getFilePath(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/$name.json';
  }

  static Future<List<TranslationRecord>> load(String name) async {
    final path = await _getFilePath(name);
    final file = File(path);
    if (!await file.exists()) return [];
    final content = await file.readAsString();
    final List<dynamic> data = jsonDecode(content);
    return data.map((e) => TranslationRecord.fromJson(e)).toList();
  }

  static Future<void> save(String name, List<TranslationRecord> records) async {
    final path = await _getFilePath(name);
    final file = File(path);
    await file.writeAsString(
      jsonEncode(records.map((e) => e.toJson()).toList()),
    );
  }
}

class TranslatePage extends StatefulWidget {
  const TranslatePage({super.key});

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final _srcCtrl = TextEditingController();
  final _dstCtrl = TextEditingController();

  final _api = ApiGatewayService();
  final AudioRecorder _recorder = AudioRecorder();
  final _player = AudioPlayer();

  bool _recording = false;
  bool _loading = false;
  String? _recordFilePath;

  List<TranslationRecord> _history = [];
  List<TranslationRecord> _favorites = [];

  static const _langs = <String, String>{
    'TRANS_LANGUAGE_IDN': 'id',
    'TRANS_LANGUAGE_ZH': 'zh',
    'TRANS_LANGUAGE_EN': 'en',
    'TRANS_LANGUAGE_HAK': 'hakka',
    'TRANS_LANGUAGE_TAI': 'tai',
  };

  String _srcLang = 'id';
  String _dstLang = 'tai';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _history = await StorageService.load("history");
    _favorites = await StorageService.load("favorites");
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _srcCtrl.dispose();
    _dstCtrl.dispose();
    _player.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _swapLang() async {
    setState(() {
      final tmp = _srcLang;
      _srcLang = _dstLang;
      _dstLang = tmp;

      final tmpText = _srcCtrl.text;
      _srcCtrl.text = _dstCtrl.text;
      _dstCtrl.text = tmpText;
    });
  }

  Future<void> _addToHistory(String src, String dst, {String? audio}) async {
    final record = TranslationRecord(
      sourceText: src,
      translatedText: dst,
      audioPath: audio,
      srcLang: _srcLang.isNotEmpty ? _srcLang : null,
      dstLang: _dstLang.isNotEmpty ? _dstLang : null,
    );
    _history.add(record);
    await StorageService.save("history", _history);
  }

  Future<void> _addToFavorites(String src, String dst, {String? audio}) async {
    final record = TranslationRecord(
      sourceText: src,
      translatedText: dst,
      audioPath: audio,
      srcLang: _srcLang.isNotEmpty ? _srcLang : null,
      dstLang: _dstLang.isNotEmpty ? _dstLang : null,
    );
    _favorites.add(record);
    await StorageService.save("favorites", _favorites);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("ADDED_TO_FAVORITES".tr())));
    }
  }

  Future<void> _clearAll() async {
    _srcCtrl.clear();
    _dstCtrl.clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("CLEARED".tr())));
    }
  }

  /// 開始錄音
  Future<void> _startRecord() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("RECORD_PERMISSION_DENIED".tr())),
        );
      }
      return;
    }

    final dir = await getTemporaryDirectory();
    _recordFilePath =
        '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _recordFilePath!,
      );
      setState(() => _recording = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("RECORD_START_FAIL".tr(args: [e.toString()]))),
        );
      }
    }
  }

  /// 停止錄音並送去 STT
  Future<void> _stopRecord() async {
    final path = await _recorder.stop();
    setState(() => _recording = false);
    if (path == null) return;

    try {
      setState(() => _loading = true);
      final bytes = await File(path).readAsBytes();
      final text = await _api.speechToText(
        wavBytes: bytes as Uint8List,
        originLang: _srcLang,
      );
      _srcCtrl.text = text;
      await _doTranslate();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("STT_TIMEOUT".tr())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// 翻譯
  Future<void> _doTranslate() async {
    final text = _srcCtrl.text.trim();
    if (text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("TRANS_EMPTY_INPUT".tr())));
      }
      return;
    }

    try {
      setState(() => _loading = true);
      final result = await _api.translate(
        text: text,
        originLang: _srcLang,
        targetLang: _dstLang,
      );
      _dstCtrl.text = result;
      await _addToHistory(text, result, audio: _recordFilePath);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("TRANSLATION_TIMEOUT".tr())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// TTS
  Future<void> _ttsPlay({required bool playSrc}) async {
    try {
      setState(() => _loading = true);
      final text = playSrc ? _srcCtrl.text.trim() : _dstCtrl.text.trim();
      if (text.isEmpty) return;

      final lang = playSrc ? _srcLang : _dstLang;
      final wav = await _api.textToSpeech(text: text, language: lang);
      await _player.stop();
      await _player.play(BytesSource(wav));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("TTS_TIMEOUT".tr())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ======== UI ========
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    const cardRadius = 16.0;

    return Scaffold(
      resizeToAvoidBottomInset: true, // <— Added
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 輸入區
                Flexible(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _bigTextCard(
                      controller: _srcCtrl,
                      hint: "TRANS_TXTINPUT".tr(),
                      title: _codeToLabel(_srcLang),
                      onClear: _clearAll,
                      //height: h * 0.26,
                      //radius: cardRadius,
                      isOutput: false,
                    ),
                  ),
                ),

                // 輸出區 (右下角小工具列)
                Flexible(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _bigTextCard(
                      controller: _dstCtrl,
                      hint: "TRANS_RESULT_OUTPUT_DEFAULT_TXT".tr(),
                      title: _codeToLabel(_dstLang),
                      onClear: _clearAll,
                      //height: h * 0.26,
                      //radius: cardRadius,
                      readOnly: true,
                      isOutput: true,
                    ),
                  ),
                ),

                // 語言選擇 + 交換（加大左右 padding；互斥選單）
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: _langDropdown(
                          _srcLang,
                          exclude: _dstLang,
                          onChanged: (v) => setState(() => _srcLang = v),
                        ),
                      ),
                      const SizedBox(width: 14),
                      _swapButton(), // 無外框
                      const SizedBox(width: 14),
                      Expanded(
                        child: _langDropdown(
                          _dstLang,
                          exclude: _srcLang,
                          onChanged: (v) => setState(() => _dstLang = v),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 底部按鈕（跳轉）
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _roundPillIcon(
                        icon: Icons.star,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FavoritePage(),
                          ),
                        ),
                      ),
                      _micButton(),
                      _roundPillIcon(
                        icon: Icons.history,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HistoryPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),

            if (_loading)
              Container(
                color: Colors.black26,
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  // ===== UI Helper =====
  Widget _bigTextCard({
    required TextEditingController controller,
    required String hint,
    required String title,
    required VoidCallback onClear,
    // required double height,
    // required double radius,
    bool readOnly = false,
    bool isOutput = false,
  }) {
    return Container(
      //height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // 標題 + 清除按鈕
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const Spacer(),
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.delete, size: 22),
                color: Colors.black87,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 文字輸入/輸出
          Expanded(
            child: RawKeyboardListener(
              focusNode: FocusNode(),
              onKey: (event) {
                if (!readOnly &&
                    event.isKeyPressed(LogicalKeyboardKey.enter) &&
                    !event.isShiftPressed &&
                    event is RawKeyDownEvent) {
                  _doTranslate();
                }
              },
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                maxLines: null,
                textInputAction:
                    readOnly ? TextInputAction.none : TextInputAction.done,
                onSubmitted: (_) {
                  if (!readOnly) _doTranslate();
                },
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          // 翻譯結果右下角工具列
          if (isOutput)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                    icon: const Icon(Icons.star_border, size: 20),
                    onPressed: () => _addToFavorites(
                        _srcCtrl.text, _dstCtrl.text,
                        audio: _recordFilePath)),
                IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: controller.text.trim()));
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text("COPIED".tr())));
                    }),
                IconButton(
                    icon: const Icon(Icons.volume_up, size: 20),
                    onPressed: () => _ttsPlay(playSrc: false)),
              ],
            ),
        ],
      ),
    );
  }

  /// 無外框交換按鈕
  Widget _swapButton() {
    return IconButton(
      onPressed: _swapLang,
      icon: const Icon(Icons.swap_horiz, color: Colors.red, size: 28),
      splashRadius: 26,
      tooltip: "TRANS_SWAP".tr(),
    );
  }

  /// 互斥語言下拉
  Widget _langDropdown(
    String value, {
    required String exclude,
    required ValueChanged<String> onChanged,
  }) {
    final filtered = _langs.entries.where((e) => e.value != exclude).toList();

    // 確保目前的 value 還有效
    String safeValue = value;
    final stillValid = filtered.any((e) => e.value == value);
    if (!stillValid) {
      safeValue = filtered.first.value;
      // 可選：onChanged(safeValue);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.red.shade200, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<String>(
        value: safeValue,
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: filtered
            .map((e) => DropdownMenuItem(value: e.value, child: Text(e.key.tr())))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget _roundPillIcon({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Container(
        height: 56,
        width: 56,
        decoration: const BoxDecoration(
          color: Color(0xFFFADFE3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }

  Widget _micButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: _recording ? _stopRecord : _startRecord,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 88,
        width: 88,
        decoration: BoxDecoration(
          color: _recording ? Colors.white : Colors.red,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
        Icons.mic,
        color: _recording ? Colors.red : Colors.white,
        size: 36,
        ),
      ),
    );
  }

  String _codeToLabel(String code) {
    return _langs.entries.firstWhere((e) => e.value == code).key.tr();
  }
}
