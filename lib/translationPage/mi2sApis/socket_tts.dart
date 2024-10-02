// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:audioplayers/audioplayers.dart';

import 'server.dart';

int cnt = 0;

class Text2Speech {
  final audioPlayer = AudioPlayer();

  // initialize data
  List<int> data = [];
  // socket state
  bool socketStatus = false;
  // service token
  final String token = "mi2stts";
  // Connect to socket
  // parameter: call back function, speech synthesized text, speech language
  // default model is man
  Future<String> connect(
      String strings, String language, BuildContext context) async {
    String speaker = "";
    String outmsg = "";
    int port = 9996;

    if (language == "tai") {
      speaker = "2897";
      language = "tw_tl";
    } else if (language == "zh") {
      port = 9998;
      speaker = "2788";
    } else if (language == "en") {
      speaker = "2897";
    } else if (language == "id") {
      speaker = "2897";
    } else if (language == "hakka") {
      return await connectHakka(strings);
    }

    outmsg = "10012@@@" +
        token +
        "@@@" +
        language +
        "@@@" +
        speaker +
        "@@@" +
        strings +
        "EOT";
    debugPrint(outmsg);
    //將outmsg轉成byte[]
    List<int> outbyte = utf8.encode(outmsg);
    debugPrint(outbyte.toString());
    //用於計算outmsg和語音檔案串接後的byte數
    var g = Uint32List(4);
    // little endian 轉 big endian
    g[0] = ((outbyte.length & 0xff000000) >>> 24);
    g[1] = ((outbyte.length & 0x00ff0000) >>> 16);
    g[2] = ((outbyte.length & 0x0000ff00) >>> 8);
    g[3] = ((outbyte.length & 0x000000ff));

    Directory tempDir = await path_provider.getTemporaryDirectory();
    // define file path
    String pathToReadAudio = '${tempDir.path}/SpeechSynthesis_$cnt.wav';

    cnt++;
    await Socket.connect(TTS_SERVER, port).then((socket) async {
      debugPrint('------Successfully connected------');
      // 向socket傳送資料
      if (language == "zh") {
        socket.add(byteconcate(g, outbyte));
      } else {
        socket.add(outbyte);
      }
      socket.flush();
      // socket監聽
      socket.listen((dataByte) async {
        debugPrint('------Data from socket------');
        // Get dataByte from socket
        // 用於串接兩個byte[]
        data = byteconcate(data, dataByte);
      }, onDone: () async {
        debugPrint("------Data form socket is done------");
        socket.destroy();

        late String jsonString;
        late Map<String, dynamic> jsonData;
        late List<int> audioBytes;

        jsonString = utf8.decode(data);
        jsonData = json.decode(jsonString);
        if (jsonData['status'] == false) {
          return;
        }
        audioBytes = base64.decode(jsonData['bytes']);

        // create file
        var file = File(pathToReadAudio);
        // write the data to file in byte

        await file.writeAsBytes(audioBytes, flush: true);
        // call back function

        audioPlayer.play(Platform.isIOS
            ? DeviceFileSource(pathToReadAudio)
            : UrlSource(pathToReadAudio));
      });
      // catch error
    }).catchError((e) {
      debugPrint("socket無法連接: $e");
      // ignore: use_build_context_synchronously
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.red[50],
            title: Text('RES_SEARCH_STT_FAIL_TITLE'.tr(),
                style: const TextStyle(color: Colors.red)),
            content: Text('STT_TIMEOUT'.tr(),
                style: const TextStyle(color: Colors.red)),
            actions: <Widget>[
              TextButton(
                child: const Text('OK', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      throw Exception('Failed to request server.');
    });
    return pathToReadAudio;
  }

  // 用於處理客語 TTS 的連接邏輯
  Future<String> connectHakka(String text) async {
    String language = "hakka";
    String speaker = "hakka_female";
    String emotion = "neutral";
    String outmsg = "10012@@@" +
        token +
        "@@@" +
        language +
        '@@@' +
        speaker +
        '@@@' +
        emotion +
        '@@@' +
        text +
        "EOT";

    List<int> outbyte = utf8.encode(outmsg);

    Directory tempDir = await path_provider.getTemporaryDirectory();
    // define file path
    String pathToReadAudio = '${tempDir.path}/HakkaSpeechSynthesis_$cnt.wav';

    cnt++;
    await Socket.connect(TTS_HAKKA_SERVER, 9994).then((socket) async {
      debugPrint('------Successfully connected to Hakka TTS------');
      // 向socket傳送資料
      socket.add(outbyte);
      socket.flush();
      // socket監聽
      socket.listen((dataByte) async {
        debugPrint('------Data from Hakka TTS socket------');
        // Get dataByte from socket
        // 用於串接兩個byte[]
        data = byteconcate(data, dataByte);
      }, onDone: () async {
        debugPrint("------Data from Hakka TTS socket is done------");
        socket.destroy();

        late String jsonString;
        late Map<String, dynamic> jsonData;
        late List<int> audioBytes;

        jsonString = utf8.decode(data);
        jsonData = json.decode(jsonString);
        if (jsonData['status'] == false) {
          return;
        }
        audioBytes = base64.decode(jsonData['bytes']);

        // create file
        var file = File(pathToReadAudio);
        // write the data to file in byte

        await file.writeAsBytes(audioBytes, flush: true);
        // call back function

        audioPlayer.play(Platform.isIOS
            ? DeviceFileSource(pathToReadAudio)
            : UrlSource(pathToReadAudio));
      });
      // catch error
    }).catchError((e) {
      debugPrint("socket無法連接: $e");
    });
    return pathToReadAudio;
  }

  //用於串接兩個byte[]
  List<int> byteconcate(List<int> a, List<int> b) {
    // 宣告 result 為 size 是 (a.length + b.length) 的 sign 32bits 的 byte[]
    List<int> result = Int32List(a.length + b.length);

    /// Java的System.arrayCopy(source, sourceOffset, target, targetOffset, length)
    /// = target.setRange(targetOffset, targetOffset + length, source, sourceOffset);
    result.setRange(
        0, a.length, a, 0); // =System.arraycopy(a, 0, result, 0, a.length);
    result.setRange(a.length, a.length + b.length, b,
        0); // =System.arraycopy(b, 0, result, a.length, b.length);

    return result;
  }
}
