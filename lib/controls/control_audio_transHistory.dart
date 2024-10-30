// ignore_for_file: file_names

import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:toastification/toastification.dart';
import 'dart:io';
// mi2s Api 在這邊把語音辨識弄好，然後把他丟到 beforeTranslatedString
import '../translationPage/mi2sApis/http_stt.dart';
import '../translationPage/mi2sApis/socket_tts.dart';
import '../translationPage/mi2sApis/translate.dart';

class TranslationRecord {
  final String input;
  String translatedText;
  String targetLanguage; // zh, en, id, tai
  final String audioPath;
  bool isStarred;

  TranslationRecord({
    required this.input,
    required this.translatedText,
    required this.targetLanguage,
    required this.audioPath,
    this.isStarred = false,
  });

  // Method to convert TranslationRecord to a JSON string
  Map<String, dynamic> toJson() {
    return {
      'input': input,
      'translatedText': translatedText,
      'targetLanguage': targetLanguage,
      'audioPath': audioPath,
      'isStarred': isStarred,
    };
  }

  // Method to create a TranslationRecord from a JSON string
  factory TranslationRecord.fromJson(Map<String, dynamic> json) {
    return TranslationRecord(
      input: json['input'],
      translatedText: json['translatedText'],
      targetLanguage: json['targetLanguage'],
      audioPath: json['audioPath'],
      isStarred: json['isStarred'],
    );
  }
}

class TranslationRecordControl {
  List<TranslationRecord> translationHistory = [];
  List<TranslationRecord> starredTranslations = [];
  String currentInput = "";
  String currentTranslation = "";

  TranslationRecordControl() {
    loadStarredTranslations();
  }

  void setStarred(int index, bool isStarred) {
    if (index >= 0 && index < translationHistory.length) {
      translationHistory[index].isStarred = isStarred;
      if (isStarred) {
        addStarred(translationHistory[index]);
      } else {
        removeStarred(translationHistory[index].input);
      }
    }
  }

  void togglestarIcon(int index, {bool existInStarred = false}) {
    debugPrint(index.toString());
    if (!translationHistory[index].isStarred && existInStarred) {
      translationHistory[index].isStarred =
          !translationHistory[index].isStarred;
    }
    if (!translationHistory[index].isStarred) {
      translationHistory[index].isStarred =
          !translationHistory[index].isStarred;
      addStarred(translationHistory[index]);
    } else {
      removeStarred(translationHistory[index].input);
    }
  }

  void addStarred(TranslationRecord record) {
    if (!starredTranslations.any((r) => r.input == record.input)) {
      starredTranslations.add(record);
      saveStarredTranslations();
    }
  }

  void removeStarred(String input) {
    starredTranslations.removeWhere((record) => record.input == input);
    int index =
        translationHistory.indexWhere((record) => record.input == input);
    if (index != -1) {
      translationHistory[index].isStarred =
          !translationHistory[index].isStarred;
    }
    saveStarredTranslations();
  }

  bool isRecordStarred(String input) {
    return starredTranslations.any((record) => record.input == input);
  }

  void setCurrentInput(String input) {
    currentInput = input;
  }

  void setCurrentTranslation(String translation) {
    currentTranslation = translation;
  }

  String getCurrentInput() {
    return currentInput;
  }

  String getCurrentTranslation() {
    return currentTranslation;
  }

  void append(TranslationRecord record) {
    debugPrint(translationHistory.length.toString());
    translationHistory.add(record);
    if (record.isStarred) {
      addStarred(record);
    }
  }

  int length() {
    return translationHistory.length;
  }

  void play(int index, BuildContext context) async {
    final audioPlayer = AudioPlayer();
    if (translationHistory[index].audioPath == 'None') {
      showCustomToast(
          context: context,
          title: '',
          body: 'TRANS_AUDIO_NOT_FOUND'.tr(),
          type: ToastificationType.warning,
          alignment: Alignment.bottomCenter,
          icon: const Icon(Icons.warning, color: Colors.white),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red[400]);
    }
    if (Platform.isIOS) {
      audioPlayer.play(DeviceFileSource(translationHistory[index].audioPath));
    } else if (Platform.isAndroid) {
      audioPlayer.play(UrlSource(translationHistory[index].audioPath));
    } else {
      audioPlayer.play(UrlSource(translationHistory[index].audioPath));
    }
  }

  TranslationRecord getItem(int index) {
    return translationHistory[index];
  }

  void remove(int index) {
    if (index >= 0 && index < translationHistory.length) {
      removeStarred(translationHistory[index].input);
      translationHistory.removeAt(index);
    }
  }

  bool isStarred(int index) {
    return translationHistory[index].isStarred;
  }

  Future<void> saveStarredTranslations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> jsonList = starredTranslations
        .map((record) => jsonEncode(record.toJson()))
        .toList();
    prefs.setStringList('starredTranslations', jsonList);
  }

  Future<void> loadStarredTranslations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? jsonList = prefs.getStringList('starredTranslations');
    if (jsonList != null) {
      starredTranslations = jsonList
          .map((jsonString) =>
              TranslationRecord.fromJson(jsonDecode(jsonString)))
          .toList();
      // Ensure all starred translations are marked as starred in the main history
      for (var starred in starredTranslations) {
        int index = translationHistory
            .indexWhere((record) => record.input == starred.input);
        if (index != -1) {
          translationHistory[index].isStarred = true;
        } else {
          // translationHistory.add(starred);
        }
      }
    }
  }
}

class AudioPlayRecordController {
  String audioPath = "";
  String currentTranslatedAudioPath = "";
  String base64String = "";
  String beforeTranslatedString = "";
  String afterTranslatedString = "";
  String origin = "id";
  String trans = "tai";
  bool error = false;

  VoidCallback refresh;

  AudioPlayRecordController(this.refresh);
  Future<void> getLanguege() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? origin = prefs.getString("fromLanguage");
    String? trans = prefs.getString("toLanguage");
    origin ??= 'id';
    trans ??= 'tai';
  }

  void swapLanguage() {
    String temp = origin;
    origin = trans;
    trans = temp;
    saveLanguage(origin, trans);
    print("origin : $origin");
    print("trans : $trans");
  }

  void setfromLanguage(String fromLanguage) {
    origin = fromLanguage;
  }

  void setToLanguage(String toLanguage) {
    trans = toLanguage;
  }

  String getFromLanguage() {
    return origin;
  }

  String getToLanguage() {
    return trans;
  }

  List<String> getLanguage() {
    return [origin, trans];
  }

  Future<void> saveLanguage(String fromLanguage, String toLanguage) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("fromLanguage", fromLanguage);
    await prefs.setString("toLanguage", toLanguage);
  }

  Future<List<String>> recognitionCurrentString(
      TranslationRecordControl recordControl, BuildContext context,
      {bool noTts = false, double screenHeight = 0}) async {
    // 從設定好的 pref 中得到資料

    debugPrint(origin);
    debugPrint(trans);

    // 設定 s2t 之後把內部翻譯好的資料放到當前的資訊裡面
    await speech2text(base64String, origin, trans, context).then((value) {
      error = false;
      if (value.isEmpty ||
          (value.length == 2 && value[0].isEmpty && value[1].isEmpty)) {
        error = true;
        return;
      }
      beforeTranslatedString = value[0];
      afterTranslatedString = value[1];
      debugPrint(value[0]);
      debugPrint(value[1]);
    });
    if (error) return [];
    if (beforeTranslatedString.isNotEmpty &&
        beforeTranslatedString != '<{silent}>') {
      recordControl.setCurrentInput(beforeTranslatedString);
      recordControl.setCurrentTranslation(afterTranslatedString);
    } else {
      // ignore: use_build_context_synchronously
      showCustomToast(
          context: context,
          title: '',
          body: 'TRANS_SILENT'.tr(),
          type: ToastificationType.warning,
          alignment: Alignment.bottomCenter,
          icon: const Icon(Icons.warning, color: Colors.white),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red[400]);
    }
    refresh();
    //合成前如果是台語的話，需要台文轉台羅才能合成
    String tempTaibun = afterTranslatedString;
    String temp = afterTranslatedString;
    if (trans == "tai") {
      try {
        tempTaibun = await translate(tempTaibun, "taibun", "tailou", context);
        afterTranslatedString = tempTaibun;
      } catch (error) {
        debugPrint("taibun2tailou error");
      }
    }
    // 翻譯完成之後立刻拿去合成

    if (!noTts && beforeTranslatedString != '<{silent}>') {
      final Text2Speech tts = Text2Speech();
      await tts.connect(afterTranslatedString, trans, context).then((value) {
        currentTranslatedAudioPath = value;
      });
    }
    afterTranslatedString = temp;
    return [
      beforeTranslatedString,
      afterTranslatedString,
      currentTranslatedAudioPath,
      trans
    ];
  }

  void setCurrentTranslatedAudioPath(String inputString) {
    currentTranslatedAudioPath = inputString;
    refresh();
  }

  String getCurrentTranslatedAudioPath() {
    return currentTranslatedAudioPath;
  }

  void setBeforeString(String inputString) {
    beforeTranslatedString = inputString;
    refresh();
  }

  String getBeforeString() {
    return beforeTranslatedString;
  }

  void setAfterString(String inputString) {
    afterTranslatedString = inputString;
    refresh();
  }

  String getAfterString() {
    return afterTranslatedString;
  }

  void setBase64String(String input64String) {
    base64String = input64String;
  }

  String getBase64String() {
    return base64String;
  }

  void setAudioPath(String inputAudioPath) {
    audioPath = inputAudioPath;
  }

  String getCurrentAudioPath() {
    return audioPath;
  }
}
