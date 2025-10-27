import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart'; // ← 使用 Kasih 自訂 AppBar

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
  const LineContactPage({super.key});

  Future<void> _launchUrl(String lineId) async {
    final Uri uri = Uri.parse('https://line.me/R/ti/p/$lineId');
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 使用 Kasih 共用 AppBar
      appBar: buildAppBar(
        context,
        subtitle: 'HOME_CAROUS_1955_TXT'.tr(), // 請在 i18n 中提供此 key
      ),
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
              children: List.generate(lineIds.length, (index) {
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
