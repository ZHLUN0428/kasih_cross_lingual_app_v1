import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controls/control_page_and_auth.dart';
import 'package:easy_localization/easy_localization.dart';

class AboutUs extends StatefulWidget {
  final IndexControl currentPage;
  const AboutUs({super.key, required this.currentPage});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  bool _isExpanded =
      false; // This controls whether the "More" section is expanded

  List<Map<String, String>> mi2sContact = [
    {
      'Name': "盧文祥老師",
      "PictUrl": "assets/developers/prof.jpg",
      "Position": "教授／App顧問",
      "Introduction":
          "自然語言處理/對話系統、網路探勘/文件探勘/醫學資訊探勘、資訊檢索跨語資訊檢索/醫學資訊檢索、多語語音辨識(台語/客語/華語)、機器翻譯.",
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

  List<Map<String, String>> mi2sTechContact = [
    {
      'Name': "丁竟烽",
      "PictUrl": "assets/developers/ding.jpg",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "p76111652@gs.ncku.edu.tw"
    },
    {
      'Name': "侯佳典",
      "PictUrl": "assets/developers/dian.png",
      "Position": "語音辨識工程師",
      "Introduction": "語音辨識技術開發",
      "Email": "p761111686@gs.ncku.edu.tw"
    },
    {
      'Name': "張凱量",
      "PictUrl": "assets/developers/liang.jpg",
      "Position": "印尼語、馬來語語音辨識引擎",
      "Introduction": "全端開發、平行程式設計",
      "Email": "cklkailiang@gmail.com"
    },
    {
      'Name': "王景霈",
      "PictUrl": "assets/developers/王景霈.jpg",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "k12795g@gmail.com"
    },
    {
      'Name': "蕭郁霖",
      "PictUrl": "",
      "Position": "語音辨識工程師",
      "Introduction": "語音辨識技術開發",
      "Email": "p76121518@gs.ncku.edu.tw"
    },
    {
      'Name': "邱家浩",
      "PictUrl": "",
      "Position": "程式設計師",
      "Introduction": "語音合成相關",
      "Email": "p76131482@gs.ncku.edu.tw"
    },
  ];

  List<Map<String, String>> nckuMedicContacts = [
    {
      'Name': "邱靜如老師",
      "PictUrl": "assets/developers/chiu.png",
      "Position": "教授／計畫主持人",
      "Introduction":
          "高齡健康促進、資訊科技在活躍老化與高齡衛生教育和疾病管理的應用(糖尿病、失智、憂鬱、衰弱與老年病症候群)、失能發展、長期追蹤資料分析、華人APP健康資訊收集與分析",
      "Email": "cjchiu@mail.ncku.edu.tw"
    },
    {
      'Name': "林淑慧老師",
      "PictUrl": "assets/developers/shiu.jpg",
      "Position": "系主任",
      "Introduction": "人力資源管理、組織行為、就業與訓練、勞動市場",
      "Email": "imlisa.shlin@gmail.com"
    },
    {
      'Name': "胡芳文老師",
      "PictUrl": "assets/developers/profiles_get_avatar.jpg",
      "Position": "副教授",
      "Introduction": "高齡照護及教育、長期照顧、急重症護理、實證護理、社區護理學",
      "Email": "kokojhlin@kmu.edu.tw"
    },
  ];

  // Function to launch URLs (call, email, or Facebook)
  void _launchUrl(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  // Show the contact options when "Contact Me" is pressed
  void _showContactOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
              Text('SETTINGS_ABOUT_US_CONTACT'.tr()), // Title for "Contact Us"
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Phone Option with the actual number
              ListTile(
                leading: Icon(Icons.phone, color: Colors.blue),
                title: Text('062353535'), // Show the actual phone number
                onTap: () {
                  Navigator.of(context).pop(); // Close the dialog
                  _launchUrl(
                      'tel:062353535'); // Immediately launch phone dialer
                },
              ),
              // Email Option with the actual email
              ListTile(
                leading: Icon(Icons.email, color: Colors.blue),
                title:
                    Text('chiu.assistant@gmail.com'), // Show the actual email
                onTap: () {
                  Navigator.of(context).pop(); // Close the dialog
                  _launchUrl(
                      'mailto:chiu.assistant@gmail.com'); // Immediately open email client
                },
              ),
              // Facebook Option with the actual link
              ListTile(
                leading: Icon(Icons.facebook, color: Colors.blue),
                title: Text(
                    'https://www.facebook.com/KasihAPP?mibextid=ZbWKwL_id'), // Show the actual Facebook link
                onTap: () {
                  Navigator.of(context).pop(); // Close the dialog
                  sendAnalytic('Kasih FB', '', '');
                  _launchUrl(
                      'https://www.facebook.com/KasihAPP?mibextid=ZbWKwL_id'); // Immediately open Facebook in the browser
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('SETTINGS_ABOUT_US_CANCEL'.tr()), // Cancel button
            ),
          ],
        );
      },
    );
  }

  // Show dialog to confirm action before launching URL
  void _showContactDialog(
      BuildContext context, String contactType, String info) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(contactType == 'Phone'
              ? 'SETTINGS_ABOUT_US_CONTACT_PHONE'.tr()
              : contactType == 'Email'
                  ? 'SETTINGS_ABOUT_US_CONTACT_EMAIL'.tr()
                  : 'SETTINGS_ABOUT_US_CONTACT_FACEBOOK'.tr()),
          content: Text(
              '${'SETTINGS_ABOUT_US_CONTACT_TEXT'.tr()} $contactType: $info?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('SETTINGS_ABOUT_US_CANCEL'.tr()), // Cancel button
            ),
            TextButton(
              onPressed: () {
                if (contactType == 'Phone') {
                  _launchUrl('tel:$info');
                } else if (contactType == 'Email') {
                  _launchUrl('mailto:$info');
                } else if (contactType == 'Facebook') {
                  _launchUrl(info);
                }
                Navigator.of(context).pop(); // Close the dialog after action
              },
              child: Text('SETTINGS_ABOUT_US_CONTACT'.tr()), // Contact button
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double contextWidth = MediaQuery.of(context).size.width;
    double leftMargin = contextWidth * 0.05;

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10.0), // Moves the content down

          Padding(
            padding: EdgeInsets.only(
              left: contextWidth *
                  0.03, // Adjust this value to move the card right
              right: contextWidth * 0.03, // To give padding on both sides
            ),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              color: Colors
                  .purple[50], // You can set your desired purple color here
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '補助機構：國科會人文處以包容為導向之科技計畫',
                      style: TextStyle(
                          fontSize: 16.0, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      '執行機構：國立成功大學「以科技創造更包容的高齡與多文化社會：外籍看護工照顧不同高齡者狀況下生活支持、環境友善、與有品質的高齡照護永續研究」計畫',
                      style: TextStyle(
                          fontSize: 16.0, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      '合作單位：GWO台灣外籍工作者發展協會',
                      style: TextStyle(
                          fontSize: 16.0, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                        height: 10.0), // Space between text and icons
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          _showContactOptions(
                              context); // Show the new pop-up with all three options
                        },
                        child: Text('SETTINGS_ABOUT_US_CONTACT'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // "計畫主持人／研究團隊" section with animation
          _buildSectionTitle("計畫主持人／研究團隊", contextWidth, leftMargin),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: nckuMedicContacts.map((contact) {
                return ContactCard(contact: contact);
              }).toList(),
            ),
          ),

          // APP/後端團隊 section with animation
          _buildSectionTitle("APP/翻譯技術", contextWidth, leftMargin),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: mi2sContact.map((contact) {
                return ContactCard(contact: contact);
              }).toList(),
            ),
          ),

          // 合成／辨識後端團隊 section with animation
          _buildSectionTitle("合成/辨識技術", contextWidth, leftMargin),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: mi2sTechContact.map((contact) {
                return ContactCard(contact: contact);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      String title, double contextWidth, double leftMargin) {
    return Padding(
      padding: EdgeInsets.only(left: leftMargin, bottom: 5.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18.0, fontWeight: FontWeight.bold, color: Colors.blue),
      ),
    );
  }
}

class ContactCard extends StatefulWidget {
  final Map<String, String> contact;

  const ContactCard({super.key, required this.contact});

  @override
  _ContactCardState createState() => _ContactCardState();
}

class _ContactCardState extends State<ContactCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
    _showContactDialog();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  void _showContactDialog() {
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('SETTINGS_ABOUT_US_PERSONAL'.tr(),
              style: const TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: contextHeight * 0.05,
                margin: EdgeInsets.only(top: contextHeight * 0.02),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${'SETTINGS_ABOUT_US_NAME'.tr()}：${widget.contact['Name']!}',
                  ),
                ),
              ),
              Container(
                height: contextHeight * 0.05,
                margin: EdgeInsets.only(top: contextHeight * 0.02),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${'SETTINGS_ABOUT_US_POSITION'.tr()}：${widget.contact['Position']!}',
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Container(
                  margin: EdgeInsets.only(top: contextHeight * 0.02),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                        '${'SETTINGS_ABOUT_US_EXPERTISE'.tr()}： ${widget.contact['Introduction']!}'),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                'SETTINGS_ABOUT_US_CANCEL'.tr(),
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                _sendEmail(widget.contact["Email"]!);
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                'SETTINGS_ABOUT_US_CONTACT'.tr(),
                style: const TextStyle(fontSize: 16, color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  void _sendEmail(String path) {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: path,
      queryParameters: {
        'subject': 'CallOut user Profile',
        'body': 'Email body content here' // Replace with actual content
      },
    );
    launchUrl(emailLaunchUri);
  }

  @override
  Widget build(BuildContext context) {
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          margin: EdgeInsets.symmetric(
              horizontal: contextWidth * 0.03, vertical: contextHeight * 0.01),
          child: Container(
            padding: const EdgeInsets.all(10.0),
            height: contextHeight * 0.15,
            width: contextWidth * 0.25,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: contextWidth * 0.07,
                  backgroundImage: AssetImage(widget.contact['PictUrl'] ?? ""),
                ),
                const SizedBox(height: 10.0),
                Text(
                  widget.contact['Name'] ?? "",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
