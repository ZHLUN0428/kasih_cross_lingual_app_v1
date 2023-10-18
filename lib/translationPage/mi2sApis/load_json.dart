// ignore_for_file: prefer_interpolation_to_compose_strings

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

Future<Map<String, dynamic>> loadJson(String phraseType) async {
  // 獲取json檔案的字串
  String jsonString =
      await rootBundle.loadString('assets/json/' + phraseType + '.json');

  // 將json字串解碼成Map
  final Map<String, dynamic> jsonData = json.decode(jsonString);

  // print(jsonData.toString());

  return jsonData;
}
