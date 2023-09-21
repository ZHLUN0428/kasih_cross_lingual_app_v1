import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

Future<Map<String, dynamic>> loadJson(String pharse_type) async {
  // 獲取json檔案的字串
  String jsonString = await rootBundle.loadString('assets/json/'+ pharse_type +'.json');

  // 將json字串解碼成Map
  final Map<String, dynamic> jsonData = json.decode(jsonString);

  // print(jsonData.toString());

  return jsonData;
}
