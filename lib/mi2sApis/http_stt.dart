import 'dart:convert';
import 'package:http/http.dart' as http;
import 'translate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'server.dart';


Future<List<String>> speech2text(String base64String,  String origin, String trans) async {
  var service_id = "";
  if(origin=='中文'.tr()){
    service_id = 'A004';
  }
  else if (origin=='英文'.tr()){
    service_id = 'A006';
  }
  else if (origin == '印尼文'.tr()){
    service_id = 'A007';
  }
  else if (origin == '台語'.tr()){
    service_id = 'A005';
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
      "service_id": service_id,
    }),
  );



  if (response.statusCode == 200) {
    print(response.statusCode.toString());
    var text_response = jsonDecode(response.body);
    print(text_response['words_list']);
    print(text_response['words_list'][0].replaceAll("<SPOKEN_NOISE>", ""));
    var translation_text = text_response['words_list'][0].replaceAll("<SPOKEN_NOISE>", "");
    if(service_id == 'A004')
    {
      translation_text = translation_text.replaceAll(" ","");
    }
    var trans_result = await translate(translation_text,origin,trans);

    List<String> results = []; // result[0]:辨識結果 ; result[1]:翻譯結果
    results.add(translation_text.toString());
    results.add(trans_result.toString());
    return results;
  } else {
    print(response.statusCode.toString());
    throw Exception('Failed to request server.');
  }
}
