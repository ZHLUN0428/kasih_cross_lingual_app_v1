// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print

import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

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
    Map<String, dynamic> data = {"text": strings, "language": language};

    try {
      final response =
          await HttpClient().postUrl(Uri.parse(TTS_SERVER)).then((req) {
        req.headers.set('Content-Type', 'application/json');
        req.add(utf8.encode(json.encode(data)));
        return req.close();
      }).timeout(Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
        ServerTimeoutDialog.showTimeoutDialog(context, 'tts');
        throw Exception('Failed to request server.');
      });

      if (response.statusCode == 200) {
        final jsonString = await response.transform(utf8.decoder).join();
        final responseData = json.decode(jsonString);

        // Extract audio data
        String? audioBase64 = responseData["audio"];
        if (audioBase64 != null) {
          List<int> audioBytes = base64.decode(audioBase64);
          Directory tempDir = await getTemporaryDirectory();
          String pathToReadAudio = '${tempDir.path}/SpeechSynthesis_$cnt.wav';
          cnt++;
          File file = File(pathToReadAudio);
          await file.writeAsBytes(audioBytes, flush: true);
          audioPlayer.play(Platform.isIOS
              ? DeviceFileSource(pathToReadAudio)
              : UrlSource(pathToReadAudio));
          return pathToReadAudio;
        } else {
          throw Exception("No audio data returned.");
        }
      } else {
        ServerTimeoutDialog.showTimeoutDialog(context, 'tts');
        throw Exception('Failed to request server.');
      }
    } catch (e) {
      debugPrint("Connection failed: $e");
      ServerTimeoutDialog.showTimeoutDialog(context, 'tts');
      throw Exception('Failed to request server.');
    }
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
