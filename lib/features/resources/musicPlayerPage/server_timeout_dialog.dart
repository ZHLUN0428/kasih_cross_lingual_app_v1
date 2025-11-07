import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Assuming you're using easy_localization for translations

const TIMEOUT_DURATION = 10; //in Seconds

class ServerTimeoutDialog {
  static Future<void> showTimeoutDialog(BuildContext context, String type) {
    String bodyMessage = '';
    switch (type) {
      case 'stt':
        bodyMessage = 'STT_TIMEOUT'.tr();
        break;
      case 'tts':
        bodyMessage = 'TTS_TIMEOUT'.tr();
        break;
      case 'translate':
        bodyMessage = 'TRANSLATION_TIMEOUT'.tr();
        break;
      case 'music':
        bodyMessage = 'MUSIC_SEARCH_TIMEOUT'.tr();
        break;
      case 'download':
        bodyMessage = 'ASSETS_TIMEOUT'.tr();
        break;
      case 'pdf':
        bodyMessage = 'PDF_SEARCH_TIMEOUT'.tr();
        break;
      default:
        bodyMessage = 'SERVER_TIMEOUT'.tr();
    }
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.red[50], // Light red background
          title: Text(
            'ALERT_ERROR_TITLE'.tr(),
            style: const TextStyle(color: Colors.red),
          ),
          content: Text(
            bodyMessage,
            style: const TextStyle(color: Colors.red),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'ALERT_ACCEPT'.tr(),
                style: const TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
