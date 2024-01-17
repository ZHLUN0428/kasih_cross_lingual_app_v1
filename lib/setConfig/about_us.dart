import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controls/control_page_and_auth.dart';

class AboutUs extends StatefulWidget {
  final IndexControl currentPage;
  const AboutUs({super.key, required this.currentPage});

  get userModel => null;

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Container(
            decoration: const BoxDecoration(color: Colors.blue),
            child: IconButton(
              icon: Image.asset("assets/backgrounds/mi2sLogo.png"),
              onPressed: () {
                launchUrl(Uri.parse("https://wmmks.csie.ncku.edu.tw/"));
              },
            )),
        const Text(
          """
2004年由盧文祥老師成立
「網路探勘暨跨語知識系統實驗室」
2017更名為「多語心智服務實驗室」
至今主要的研究方向如下:
．自然語言處理/對話系統
．多語語音辨識 (台語/客語/華語)
．文件探勘
．網路探勘
．醫學資訊探勘
．資訊檢索
．跨語資訊檢索
．醫學資訊檢索
．機器翻譯
需要任何合作以及邀約請點選以下按鈕
            """,
          style: TextStyle(fontSize: 18),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.width * 0.15,
          width: MediaQuery.of(context).size.width,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                splashFactory: InkSparkle.splashFactory,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white),
            onPressed: _sendEmail,
            child: const Text(
              "Contact Us",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
        )
      ]),
    );
  }

  void _sendEmail() {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'whlu@mail.ncku.edu.tw',
      queryParameters: {
        'subject': 'CallOut user Profile',
        'body': widget.userModel?.username ?? ''
      },
    );
    launchUrl(emailLaunchUri);
  }
}
