import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const List<String> lineIds = [
  '@1955mw_ph',
  '@1955mw_tw',
  '@1955mw_id',
  '@1955mw_vn',
];

class LineContactPage extends StatelessWidget {
  const LineContactPage({super.key});

  Future<void> _launchUrl(String lineId) async {
    final Uri uri = Uri.parse('https://line.me/R/ti/p/$lineId');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw '無法啟動 $uri';
      }
    } catch (e) {
      // 處理錯誤情況，可以顯示提示信息或紀錄錯誤
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('聯繫我們'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(
              'https://example.com/your-image-url.jpg', // 替換為你的圖片URL
              height: 200,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 20),
            const Text(
              '歡迎聯繫我們！請通過以下任一 LINE 帳號與我們取得聯繫，我們將為您提供最好的服務。',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: 60, // 設定按鈕的寬度
                  height: 60, // 設定按鈕的高度
                  child: IconButton(
                    icon: const Icon(
                      Icons.message,
                      color: Colors.green,
                      size: 40,
                    ),
                    onPressed: () => _launchUrl(lineIds[index]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(const MaterialApp(
    home: LineContactPage(),
  ));
}
