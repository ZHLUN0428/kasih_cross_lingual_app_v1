import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'set_language_page.dart';
import 'about_us.dart'; // ⚡ 記得路徑要跟你的專案一致

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: contextWidth * 0.06,
          vertical: contextHeight * 0.02,
        ),
        children: [
          _buildBtn(
            context,
            "ACC_HOME_LANG_BTN".tr(), // 語言設定
            Icons.language_rounded,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SetLanguagePage()),
              );
            },
          ),
          _buildBtn(
            context,
            "ACC_FAQ_BTN".tr(), // FAQ
            Icons.question_answer,
            () async {
              launchUrl(Uri.parse(
                "https://docs.google.com/forms/d/e/1FAIpQLSciV9CkEKQFowXqZNfMOCdBSywBjl9K-i5bVJqU2hfEU2XG-A/viewform?usp=sf_link",
              ));
            },
          ),
          _buildBtn(
            context,
            "ACC_ABOUT_US".tr(), // 關於我們
            Icons.info_outline,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutUs()),
              );
            },
          ),
          _buildBtn(
            context,
            "ACC_PRIVACY".tr(), // 隱私權
            Icons.security_rounded,
            () async {
              launchUrl(Uri.parse(
                "https://www.privacypolicies.com/live/12c2de05-b640-4029-8482-37eb71d36025",
              ));
            },
          ),
        ],
      ),
    );
  }

  /// 🔹 卡片按鈕樣式
  Widget _buildBtn(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    return Container(
      margin: EdgeInsets.only(bottom: contextHeight * 0.02),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 1,
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          padding: EdgeInsets.symmetric(
            vertical: contextHeight * 0.03,
            horizontal: contextWidth * 0.04,
          ),
        ),
        onPressed: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.black54, size: 28 / textScale),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20 / textScale,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
