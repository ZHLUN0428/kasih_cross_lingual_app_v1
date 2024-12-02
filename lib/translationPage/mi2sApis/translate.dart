// ignore_for_file: non_constant_identifier_names, avoid_print

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'server.dart';

Future<String> translate(String translation_text, String origin, String trans,
    BuildContext context) async {
  final response = await http
      .post(
    Uri.parse(TRANS_SERVER),
    headers: <String, String>{
      'Content-Type': 'application/json',
    },
    body: jsonEncode(<String, String>{
      "text": translation_text,
      "origin_lang": origin,
      "target_lang": trans
    }),
  )
      .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
    return http.Response("Request Time Out", 404);
  });

  if (response.statusCode == 200) {
    var trans_response = jsonDecode(response.body);
    return trans_response['translation'];
  } else {
    print(response.statusCode.toString());
    print('Response body: ${response.body}');
    // ignore: use_build_context_synchronously
    ServerTimeoutDialog.showTimeoutDialog(context, 'translate');
    throw Exception('Failed to request server.');
  }
}
