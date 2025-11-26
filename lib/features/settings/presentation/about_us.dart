import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';

/// 關於我們頁面
class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  // ====== 成員資料 ======

  // 計畫主持人／研究團隊
  final List<Map<String, String>> nckuMedicContacts = [
    {
      'Name': "邱靜如老師",
      "PictUrl": "assets/developers/chiu.png",
      "Position": "教授／計畫主持人",
      "Introduction":
          "高齡健康促進、活躍老化、疾病管理、長期照護、老年病症候群、APP健康資訊收集與分析",
      "Email": "cjchiu@mail.ncku.edu.tw",
    },
    {
      'Name': "林淑慧老師",
      "PictUrl": "assets/developers/shiu.jpg",
      "Position": "系主任",
      "Introduction": "人力資源管理、組織行為、就業與訓練、勞動市場",
      "Email": "imlisa.shlin@gmail.com",
    },
    {
      'Name': "胡芳文老師",
      "PictUrl": "assets/developers/profiles_get_avatar.jpg",
      "Position": "副教授",
      "Introduction": "高齡照護及教育、長期照顧、急重症護理、社區護理學",
      "Email": "kokojhlin@kmu.edu.tw",
    },
  ];

  // APP/翻譯技術團隊
  final List<Map<String, String>> mi2sContact = [
    {
      'Name': "盧文祥老師",
      "PictUrl": "assets/developers/prof.jpg",
      "Position": "教授／App顧問",
      "Introduction":
          "自然語言處理/對話系統、跨語資訊檢索、多語語音辨識(台語/客語/華語)、機器翻譯",
      "Email": "whlu@mail.ncku.edu.tw",
      "Phone": "062353535",
      "Facebook": "https://www.facebook.com"
    },
    {
      'Name': "李熙堃",
      "PictUrl": "assets/developers/IMG_4320.JPG",
      "Position": "程式設計師",
      "Introduction": "後端開發、前端開發、機器翻譯",
      "Email": "joshualee032190@gmail.com",
      "Phone": "062353535",
      "Facebook": "https://www.facebook.com"
    },
    {
      'Name': "傅孟楷",
      "PictUrl": "assets/developers/36613.jpg",
      "Position": "PM／程式設計師",
      "Introduction": "後端開發、前端開發、機器翻譯",
      "Email": "nelson10812137@gmail.com",
      "Phone": "062353535",
      "Facebook": "https://www.facebook.com"
    },
    {
      'Name': "吳仲倫",
      "PictUrl": "",
      "Position": "程式設計師",
      "Introduction": "機器翻譯",
      "Email": "p76131092@gs.ncku.edu.tw",
      "Phone": "062353535",
      "Facebook": "https://www.facebook.com"
    },
    {
      'Name': "李宗翰",
      "PictUrl": "assets/developers/194113.jpg",
      "Position": "程式設計師",
      "Introduction": "前端開發",
      "Email": "P76121429@gs.ncku.edu.tw",
      "Phone": "062353535",
      "Facebook": "https://www.facebook.com"
    },
  ];

  // 合成／辨識技術團隊
  final List<Map<String, String>> mi2sTechContact = [
    {
      'Name': "丁竟烽",
      "PictUrl": "assets/developers/ding.jpg",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "p76111652@gs.ncku.edu.tw",
    },
    {
      'Name': "侯佳典",
      "PictUrl": "assets/developers/dian.png",
      "Position": "語音辨識工程師",
      "Introduction": "語音辨識技術開發",
      "Email": "p761111686@gs.ncku.edu.tw",
    },
    {
      'Name': "張凱量",
      "PictUrl": "assets/developers/liang.jpg",
      "Position": "程式設計師",
      "Introduction": "印尼語、馬來語語音辨識引擎／全端開發",
      "Email": "cklkailiang@gmail.com",
    },
    {
      'Name': "王景霈",
      "PictUrl": "assets/developers/王景霈.jpg",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "k12795g@gmail.com",
    },
    {
      'Name': "蕭郁霖",
      "PictUrl": "",
      "Position": "語音辨識工程師",
      "Introduction": "語音辨識技術開發",
      "Email": "p76121518@gs.ncku.edu.tw",
    },
    {
      'Name': "邱家浩",
      "PictUrl": "",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "p76131482@gs.ncku.edu.tw",
    },
  ];

  /// 打開網址 (電話 / Email / FB)
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    double contextWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "ACC_ABOUT_US".tr()), // 副標題：語言
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== 計畫簡介 =====
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              color: Colors.purple[50],
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '補助機構：國科會人文處以包容為導向之科技計畫',
                      style: TextStyle(
                          fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '執行機構：國立成功大學「以科技創造更包容的高齡與多文化社會」計畫',
                      style: TextStyle(
                          fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '合作單位：GWO台灣外籍工作者發展協會',
                      style: TextStyle(
                          fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              color: Colors.purple[50],
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '補助單位：客家委員會',
                      style: TextStyle(
                          fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '執行單位：國立成功大學 資訊工程學系 客華台英印尼語多語健樂溝通服務App開發計畫 (2025-2026)',
                      style: TextStyle(
                          fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            _buildSection("計畫主持人／研究團隊", nckuMedicContacts, contextWidth),
            const SizedBox(height: 20),
            _buildSection("APP/翻譯技術", mi2sContact, contextWidth),
            const SizedBox(height: 20),
            _buildSection("合成／辨識技術", mi2sTechContact, contextWidth),
          ],
        ),
      ),
    );
  }

  /// 區塊標題 + 橫向卡片
  Widget _buildSection(
      String title, List<Map<String, String>> contacts, double contextWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: contacts.map((c) => _buildContactCard(c, contextWidth)).toList(),
          ),
        ),
      ],
    );
  }

  /// 單一卡片
  Widget _buildContactCard(Map<String, String> contact, double contextWidth) {
    return GestureDetector(
      onTap: () {
        _showContactDialog(contact);
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Container(
          width: contextWidth * 0.45,
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundImage: (contact['PictUrl'] ?? "").isNotEmpty
                    ? AssetImage(contact['PictUrl']!)
                    : const AssetImage("assets/developers/default.png"),
              ),
              const SizedBox(height: 8),
              Text(contact['Name'] ?? "",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(contact['Position'] ?? "",
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  /// 詳細對話框
  void _showContactDialog(Map<String, String> contact) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(contact['Name'] ?? ""),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((contact['Position'] ?? "").isNotEmpty)
                Text("職位：${contact['Position']}"),
              const SizedBox(height: 6),
              if ((contact['Introduction'] ?? "").isNotEmpty)
                Text("專長：${contact['Introduction']}"),
              const SizedBox(height: 6),
              if ((contact['Email'] ?? "").isNotEmpty)
                InkWell(
                  onTap: () => _launchUrl("mailto:${contact['Email']}"),
                  child: Text(contact['Email']!,
                      style: const TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline)),
                ),
              if ((contact['Phone'] ?? "").isNotEmpty)
                InkWell(
                  onTap: () => _launchUrl("tel:${contact['Phone']}"),
                  child: Text(contact['Phone']!,
                      style: const TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline)),
                ),
              if ((contact['Facebook'] ?? "").isNotEmpty)
                InkWell(
                  onTap: () => _launchUrl(contact['Facebook']!),
                  child: const Text("Facebook",
                      style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline)),
                ),
            ],
          ),
          actions: [
            TextButton(
              child: Text("CLOSE".tr()),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      },
    );
  }
}
