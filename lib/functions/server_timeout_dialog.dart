import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Assuming you're using easy_localization for translations

class ServerTimeoutDialog {
  static Future<void> showTimeoutDialog(BuildContext context) {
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
            'STT_TIMEOUT'.tr(),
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
