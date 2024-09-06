// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'translate.dart';

import 'server.dart';

Future<List<String>> speech2text(
    String base64String, String origin, String trans) async {
  var serviceId = "";

  if (origin == "zh") {
    serviceId = 'A004';
  } else if (origin == "en") {
    serviceId = 'A006';
  } else if (origin == "id") {
    serviceId = 'A007';
  } else if (origin == "tai") {
    serviceId = 'A005';
  }

  if (origin == "id") {
    // 目前印尼文套用到 kevin 架設的 whisper API
    final response = await http.post(
      Uri.parse(ASR_INDO_DEEPL_SERVER),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio": base64String,
        "source": "kasih",
      }),
    );
    if (response.statusCode == 200) {
      var textResponse = response.body.toString();
      var translationText = textResponse.trim();
      var transResult = await translate(translationText, origin, trans);
      List<String> results = []; // result[0]:辨識結果 ; result[1]:翻譯結果
      results.add(translationText.toString());
      results.add(transResult.toString());
      return results;
    } else {
      print(response.statusCode.toString());
      throw Exception('Failed to request server.');
    }
  } else if (origin == "hakka") {
    // 客語套用特定的 API
    final response = await http.post(
      Uri.parse(ASR_HAKKA_SERVER),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio": base64String,
        "lang": "Hai Lu & South Four Countries",
        "source": "kasih",
      }),
    );
    if (response.statusCode == 200) {
      var textResponse = response.body.toString();
      var translationText = textResponse.trim();
      var transResult = await translate(translationText, origin, trans);
      List<String> results = []; // result[0]:辨識結果 ; result[1]:翻譯結果
      results.add(translationText.toString());
      results.add(transResult.toString());
      return results;
    } else {
      print(response.statusCode.toString());
      throw Exception('Failed to request server.');
    }
  } else {
    final response = await http.post(
      Uri.parse(ASR_SERVER),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio_data": base64String,
        "audio_format": "wav",
        "token": "2023@asr@MigrantWorkers",
        "service_id": serviceId,
      }),
    );
    if (response.statusCode == 200) {
      var textResponse = jsonDecode(response.body);
      var translationText =
          textResponse['words_list'][0].replaceAll("<SPOKEN_NOISE>", "");
      if (serviceId == 'A004') {
        translationText = translationText.replaceAll(" ", "");
      }
      var transResult = await translate(translationText, origin, trans);

      List<String> results = []; // result[0]:辨識結果 ; result[1]:翻譯結果
      results.add(translationText.toString());
      results.add(transResult.toString());
      return results;
    } else {
      print(response.statusCode.toString());
      throw Exception('Failed to request server.');
    }
  }
}
