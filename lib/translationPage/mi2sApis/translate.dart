// ignore_for_file: non_constant_identifier_names, avoid_print

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'server.dart';

Future<String> translate(String audioBase64, String origin, String target,
    BuildContext context) async {
  // Log the request details
  print('Origin language: $origin');
  print('Target language: $target');
  print('Audio length: ${audioBase64.length}'); // Length of Base64 string

  try {
    final response = await http
        .post(
      Uri.parse(TRANS_SERVER), // Update with the actual endpoint for audio
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        "audio": audioBase64, // Send the Base64 audio string
        "origin_lang": origin, // Source language
        "target_lang": target, // Target language
      }),
    )
        .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
      return http.Response("Request Time Out", 404);
    });

    if (response.statusCode == 400) {
      print("Server rejected the input: ${response.body}");
      throw Exception("Invalid input: ${response.body}");
    }

    if (response.statusCode == 200) {
      var trans_response = jsonDecode(response.body);
      print('Translation Response: $trans_response');
      return trans_response['translation'] ?? 'No translation available';
    } else {
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      // Show a timeout dialog
      ServerTimeoutDialog.showTimeoutDialog(context, 'translate');
      throw Exception('Failed to request server.');
    }
  } catch (e) {
    print('Error during translation request: $e');
    ServerTimeoutDialog.showTimeoutDialog(context, 'translate');
    rethrow;
  }
}
