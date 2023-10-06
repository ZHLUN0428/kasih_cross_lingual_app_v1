// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'translate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'server.dart';

Future<List<String>> speech2text(
    String base64String, String origin, String trans) async {
  var serviceId = "";
  if (origin == '中文'.tr()) {
    serviceId = 'A004';
  } else if (origin == '英文'.tr()) {
    serviceId = 'A006';
  } else if (origin == '印尼文'.tr()) {
    serviceId = 'A007';
  } else if (origin == '台語'.tr()) {
    serviceId = 'A005';
  }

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
    print(response.statusCode.toString());
    var textResponse = jsonDecode(response.body);
    print(textResponse['words_list']);
    print(textResponse['words_list'][0].replaceAll("<SPOKEN_NOISE>", ""));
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
