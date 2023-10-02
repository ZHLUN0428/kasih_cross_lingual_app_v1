// ignore_for_file: non_constant_identifier_names, avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'server.dart';

Future<String> translate(
    String translation_text, String orgin, String trans) async {
  // TODO: 這邊的表達式只是為了應急老師的要求處理的
  var model = 'zh2id_kevin';
  if (orgin == '中文' || orgin == "Cina" || orgin == "Chinese") {
    if (trans == '英文' || trans == "English" || trans == "Inggris") {
      model = 'zh2en_0406Osborn';
    } else if (trans == '印尼文' ||
        trans == "Indonesia" ||
        trans == "Indonesian") {
      model = 'zh2id_kevin';
    } else if (trans == '台語' || trans == "Taiwan" || trans == "Taiwanese") {
      model = 'zh2tai';
    }
  } else if (orgin == '英文' || orgin == "Inggris" || orgin == "English") {
    if (trans == '中文' || trans == "Cina" || trans == "Chinese") {
      model = 'en2zh_0416Osborn';
    } else if (trans == "印尼文" ||
        trans == "Indonesia" ||
        trans == "Indonesian") {
      model = 'en2id';
    } else if (trans == "台語" || trans == "Taiwan" || trans == "Taiwanese") {
      model = 'en2tai';
    }
  } else if (orgin == '印尼文' || orgin == "Indonesia" || orgin == "Indonesian") {
    if (trans == '中文' || trans == "Cina" || trans == "Chinese") {
      model = 'id2zh_kevin';
    } else if (trans == "台語" || trans == "Taiwan" || trans == "Taiwanese") {
      model = 'id2tai';
    } else if (trans == '英文' || trans == "English" || trans == "Inggris") {
      model = 'id2en';
    }
  } else if (orgin == '台語' || orgin == "Taiwan" || orgin == "Taiwanese") {
    if (trans == '中文' || trans == "Cina" || trans == "Chinese") {
      model = 'tai2zh';
    } else if (trans == "印尼文" ||
        trans == "Indonesia" ||
        trans == "Indonesian") {
      model = "tai2id";
    } else if (trans == '英文' || trans == "English" || trans == "Inggris") {
      model = 'tai2en';
    }
  }

  final response = await http.post(
    Uri.parse(TRANS_SERVER),
    headers: <String, String>{
      'Content-Type': 'application/json',
    },
    body: jsonEncode(
        <String, String>{"translation_text": translation_text, "model": model}),
  );

  if (response.statusCode == 200) {
    var trans_response = jsonDecode(response.body);
    print(trans_response['after_translation']);
    return trans_response['after_translation'];
  } else {
    print(response.statusCode.toString());
    throw Exception('Failed to request server.');
  }
}
