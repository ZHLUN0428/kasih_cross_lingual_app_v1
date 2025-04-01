import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class SurveyPopup {
  static Future<void> show(BuildContext context) async {
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15), // Rounded corners
            ),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "SURVEY_TITLE".tr(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "SURVEY_MESSAGE".tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),

                    // Buttons Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Decline Button (Grey)
                        TextButton(
                          onPressed: () {
                            if (context.mounted) Navigator.of(dialogContext).pop();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey, // Grey text
                            textStyle: const TextStyle(fontSize: 16),
                          ),
                          child: Text("SURVEY_LATER".tr()),
                        ),

                        // Accept Button (Blue)
                        TextButton(
                          onPressed: () async {
                            final Uri surveyUrl = Uri.parse("https://docs.google.com/forms/d/e/1FAIpQLSfttksopklZQDEUYLiit3_IG8Fhn_JtuYGaxYbGlNFWWxIZzA/viewform");
                            if (await canLaunchUrl(surveyUrl)) {
                              await launchUrl(surveyUrl, mode: LaunchMode.externalApplication);
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Could not open the survey link.")),
                                );
                              }
                            }
                            if (context.mounted) Navigator.of(dialogContext).pop();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.blue, // Blue text
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          child: Text("SURVEY_TAKE".tr()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
  }
}
