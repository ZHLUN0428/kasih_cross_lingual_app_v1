// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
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
  Future<String> connect(String strings, String language) async {
    String speaker = "";
    String outmsg = "";
    int port = 10002;

    if (language == "tai") {
      speaker = "F77";
      language = "tw_ctl";
    } else if (language == "zh") {
      speaker = "podF01";
      language = 'zh';
    } else if (language == "en") {
      speaker = "enF10";
      language = 'en';
    }
    /* 印尼文的時候會有不同的呼叫方法 */
    if (language == "id") {
      outmsg = token + "@@@" + strings;
      port = 10018;
    } else {
      outmsg = token + "@@@" + strings + "@@@" + speaker + "@@@" + language;
    }

    //將outmsg轉成byte[]
    List<int> outbyte = utf8.encode(outmsg);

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
      print('------Successfully connected------');
      // 向socket傳送資料
      socket.add(byteconcate(g, outbyte));
      socket.flush();
      // socket監聽
      socket.listen((dataByte) async {
        print('------Data from socket------');
        // Get dataByte from socket
        // 用於串接兩個byte[]
        data = byteconcate(data, dataByte);

        // print(data);
      }, onDone: () async {
        print("------Data form socket is done------");
        socket.destroy();
        late String jsonString;
        late Map<String, dynamic> jsonData;
        late List<int> audioBytes;
        if (language == "id") {
          audioBytes = data;
        } else {
          jsonString = utf8.decode(data);
          jsonData = json.decode(jsonString);
          if (jsonData['status'] == false) {
            return;
          }
          audioBytes = base64.decode(jsonData['bytes']);
        }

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
      print("socket無法連接: $e");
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
