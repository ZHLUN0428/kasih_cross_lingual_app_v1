import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'package:kasih_cross_lingual_app/functions/toast.dart';
import 'package:toastification/toastification.dart';
import 'server.dart';

Future<String> speech2text(
    String base64String, String origin, BuildContext context) async {
  try {
    final response = await http
        .post(
      Uri.parse(ASR_WHISPER_SERVER),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio": base64String,
        "origin_lang": origin, // 傳入根據 origin 決定的語言參數
      }),
    )
        .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
      return http.Response("Request Time Out", 404);
    });

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body)['transcription'];
      if (responseData == '<{silent}>') {
        showCustomToast(
            context: context,
            title: '',
            body: 'TRANS_SILENT'.tr(),
            type: ToastificationType.warning,
            alignment: Alignment.bottomCenter,
            icon: const Icon(Icons.warning, color: Colors.white),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red[400]);
      }
      return responseData;
    } else {
      // Show error dialog
      debugPrint(response.statusCode.toString());
      throw Exception('Failed to request server.');
    }
  } on Exception catch (e) {
    debugPrint(e.toString());
    // ignore: use_build_context_synchronously
    ServerTimeoutDialog.showTimeoutDialog(context, 'stt');
    return "";
  }
}
