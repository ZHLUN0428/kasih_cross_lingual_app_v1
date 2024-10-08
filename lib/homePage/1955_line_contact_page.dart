import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';

// https://line.me/en/logo LIne版權規範 有時間再依照規範放圖示
const List<String> lineIds = [
  '@1955mw_ph',
  '@1955mw_tw',
  '@1955mw_id',
  '@1955mw_vn',
];

const List<String> lineDescriptions = [
  'English',
  '中文',
  'Indonesia',
  'Tiếng Việt',
];

class LineContactPage extends StatelessWidget {
  const LineContactPage({super.key, required this.currentPage});
  final IndexControl currentPage;

  Future<void> _launchUrl(String lineId) async {
    sendAnalytic('移工服務Line', '', '');
    final Uri uri = Uri.parse('https://line.me/R/ti/p/$lineId');
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.asset(
              'assets/1955/poster.png',
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            Text(
              'HOME_1955_DESC_TXT'.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return Column(
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: IconButton(
                        icon: const Icon(
                          Icons.message,
                          color: Colors.green,
                          size: 40,
                        ),
                        onPressed: () => _launchUrl(lineIds[index]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lineDescriptions[index],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
