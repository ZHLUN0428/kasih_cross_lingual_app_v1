import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'translate.dart';
import 'server.dart';

Future<List<String>> speech2text(String base64String, String origin,
    String trans, BuildContext context) async {
  String langParam;
  // 印尼文：Indonesia
  // 英文：English
  // 中文：Chinese & Taiwanese
  // 台語：TA and ZH Medical V1
  // 客語：Hakka
  switch (origin) {
    case "id":
      langParam = "Indonesia";
      break;
    case "en":
      langParam = "English";
      break;
    case "zh":
      langParam = "Chinese & Taiwanese";
      break;
    case "tai":
      langParam = "TA and ZH Medical V1";
      break;
    case "hakka":
      langParam = "Hakka";
      break;
    default:
      throw Exception('Unsupported language for speech recognition.');
  }
  try {
    final response = await http
        .post(
      Uri.parse(ASR_WHISPER_SERVER),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio": base64String,
        "lang": langParam, // 傳入根據 origin 決定的語言參數
        "source": "kasih",
      }),
    )
        .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
      return http.Response("Request Time Out", 404);
    });

    if (response.statusCode == 200) {
      var textResponse = response.body.toString();
      var translationText = textResponse.trim();
      // ignore: use_build_context_synchronously
      var transResult =
          await translate(translationText, origin, trans, context);
      List<String> results = []; // result[0]:辨識結果 ; result[1]:翻譯結果
      results.add(translationText.toString());
      results.add(transResult.toString());
      return results;
    } else {
      // Show error dialog
      debugPrint(response.statusCode.toString());
      throw Exception('Failed to request server.');
    }
  } on Exception catch (e) {
    debugPrint(e.toString());
    // ignore: use_build_context_synchronously
    ServerTimeoutDialog.showTimeoutDialog(context, 'stt');
    return ["", ""];
  }
}
