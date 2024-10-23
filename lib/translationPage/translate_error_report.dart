import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:easy_localization/easy_localization.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:convert';

class TranslationErrorReport {
  // Method to show the error report dialog
  static void showReportErrorDialog({
    required BuildContext context,
    required String fromLanguage,
    required String toLanguage,
    required String originalText,
    required String wrongTranslation,
    required Map<String, String> languageListMap,
  }) {
    TextEditingController correctTranslationController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('REPORT_ERROR_TITLE'.tr()), // Localized title
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${'REPORT_INPUT_LANGUAGE'.tr()}: ${languageListMap[fromLanguage]}'),
                Text('${'REPORT_TARGET_LANGUAGE'.tr()}: ${languageListMap[toLanguage]}'),
                Text('${'REPORT_ORIGINAL_TEXT'.tr()}: $originalText'),
                Text('${'REPORT_WRONG_TRANSLATION'.tr()}: $wrongTranslation'),
                TextField(
                  controller: correctTranslationController,
                  decoration: InputDecoration(
                    labelText: 'REPORT_CORRECT_TRANSLATION'.tr(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('CANCEL'.tr()), // Localized cancel button
            ),
            TextButton(
              onPressed: () {
                String correctTranslation = correctTranslationController.text;
                // Check if the correction input is empty
                if (correctTranslation.isEmpty) {
                  Fluttertoast.showToast(
                    msg: 'TRANS_EMPTY_INPUT'.tr(),  // Localized message
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                  return; // Prevent submission if correction is empty
                }

                // Define the model based on the input and target languages
                String model = determineModel(fromLanguage, toLanguage);
                saveErrorReportToServer(
                  inputLanguage: fromLanguage,
                  targetLanguage: toLanguage,
                  originalText: originalText,
                  wrongTranslation: wrongTranslation,
                  correctTranslation: correctTranslation,
                  model: model,
                );
                Navigator.of(context).pop(); // Close dialog after saving
                showThankYouDialog(context);
              },
              child: Text('SUBMIT'.tr()), // Localized submit button
            ),
          ],
        );
      },
    );
  }

  // Thank you dialog
  static void showThankYouDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('THANK_YOU_TITLE'.tr()), // Localized title
          content: Text('THANK_YOU_MESSAGE'.tr()), // Localized message
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text('OK'.tr()), // Localized OK button
            ),
          ],
        );
      },
    );
  }

  // Save error report to the server
  static void saveErrorReportToServer({
    required String inputLanguage,
    required String targetLanguage,
    required String originalText,
    required String wrongTranslation,
    required String correctTranslation,
    required String model,
  }) async {
    Map<String, dynamic> errorReport = {
      'input_language': inputLanguage,
      'target_language': targetLanguage,
      'original_text': originalText,
      'wrong_translation': wrongTranslation,
      'correct_translation': correctTranslation,
      'model': model,
    };

    final url = Uri.parse('http://140.116.245.149:8865/submit_correction');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(errorReport),
      ).timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          Fluttertoast.showToast(
            msg: "CORRECTION_TIMEOUT".tr(),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.orange,
            textColor: Colors.white,
          );
          return http.Response('Request Timeout', 408);
        },
      );

      if (response.statusCode == 200) {
        Fluttertoast.showToast(
          msg: "CORRECTION_SUCCESS".tr(),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: "CORRECTION_FAILED".tr(),
          toastLength: Toast.LENGTH_SHORT,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (error) {
      Fluttertoast.showToast(
        msg: "CORRECTION_ERROR".tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  // Determine the model based on input and target language
  static String determineModel(String inputLanguage, String targetLanguage) {
    if (inputLanguage == "zh") {
      if (targetLanguage == "en") {
        return 'zh2en_0406Osborn';
      } else if (targetLanguage == "id") {
        return 'zh2id_kevin';
      } else if (targetLanguage == "tai") {
        return 'zh2tai';
      }
    } else if (inputLanguage == "en") {
      if (targetLanguage == "zh") {
        return 'en2zh_0416Osborn';
      } else if (targetLanguage == "id") {
        return 'en2id';
      } else if (targetLanguage == "tai") {
        return 'en2tai';
      }
    } else if (inputLanguage == "id") {
      if (targetLanguage == "zh") {
        return 'id2zh_kevin';
      } else if (targetLanguage == "tai") {
        return 'id2tai';
      }
    } else if (inputLanguage == "tai") {
      if (targetLanguage == "zh") {
        return 'tai2zh';
      } else if (targetLanguage == "id") {
        return "tai2id";
      }
    }
    return 'default_model';
  }
}
