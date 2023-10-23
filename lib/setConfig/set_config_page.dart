import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:circle_flags/circle_flags.dart'; // 圓形的國旗
import 'package:url_launcher/url_launcher.dart';
import '../controls/control_page_and_auth.dart';

class SetConfigPage extends StatefulWidget {
  final IndexControl currentPage;
  const SetConfigPage({super.key, required this.currentPage});

  @override
  State<SetConfigPage> createState() => _SetConfigPageState();
}

class _SetConfigPageState extends State<SetConfigPage> {
  // 這邊找個方式讀取
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double leftRightMargin = contextWidth * 0.06;
    final double labelTextMargin = contextWidth * 0.08;
    int countdown = 0;
    return Container(
      margin: EdgeInsets.only(
          top: contextHeight * 0.02,
          left: leftRightMargin,
          right: leftRightMargin),
      child: Column(
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                backgroundColor: Colors.grey[100]),
            onPressed: () {
              Widget widgetHolder =
                  SetLanguagePage(currentPage: widget.currentPage);
              widget.currentPage.pagePush(
                  context.widget, widgetHolder); // 在這行就會自動 setstate 所以不需要特別弄

              widget.currentPage.refresh();
            }, // 這裡進入設定頁面
            child: Container(
                height: contextHeight * 0.1,
                padding: EdgeInsets.only(
                    top: contextHeight * 0.01, bottom: contextHeight * 0.01),
                child: Row(
                  children: [
                    Container(
                      margin: EdgeInsets.only(right: labelTextMargin),
                      width: contextWidth * 0.06,
                      child: const Icon(
                        Icons.language_rounded,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "ACC_HOME_LANG_BTN".tr(),
                        style: TextStyle(
                            fontSize: 28 / textScale, color: Colors.black54),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: 16),
                      width: 24,
                      child: const Icon(
                        Icons.arrow_right,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                  ],
                )),
          ),
          Container(
            margin: EdgeInsets.only(top: contextHeight * 0.02),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  backgroundColor: Colors.grey[100]),
              onPressed: () async {
                // TODO 改成他們給的表單
                launchUrl(Uri.parse(
                    "https://docs.google.com/forms/d/e/1FAIpQLSciV9CkEKQFowXqZNfMOCdBSywBjl9K-i5bVJqU2hfEU2XG-A/viewform?usp=sf_link"));
              }, // 這裡進入設定頁面
              child: Container(
                  height: contextHeight * 0.1,
                  padding: EdgeInsets.only(
                      top: contextHeight * 0.01, bottom: contextHeight * 0.01),
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: labelTextMargin),
                        width: contextWidth * 0.06,
                        child: const Icon(
                          Icons.perm_device_information_rounded,
                          color: Colors.black54,
                          size: 40,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          "ACC_FAQ_BTN".tr(),
                          style: TextStyle(
                              fontSize: 28 / textScale, color: Colors.black54),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 16),
                        width: 24,
                        child: const Icon(
                          Icons.arrow_right,
                          color: Colors.black54,
                          size: 40,
                        ),
                      ),
                    ],
                  )),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: contextHeight * 0.02),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  backgroundColor: Colors.grey[100]),
              onPressed: _signOut, // 這裡進入設定頁面
              child: Container(
                  height: contextHeight * 0.1,
                  padding: EdgeInsets.only(
                      top: contextHeight * 0.01, bottom: contextHeight * 0.01),
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: labelTextMargin),
                        width: contextWidth * 0.06,
                        child: const Icon(
                          Icons.logout,
                          color: Colors.black54,
                          size: 40,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          "ACC_LOGOUT_BTN".tr(),
                          style: TextStyle(
                              fontSize: 28 / textScale, color: Colors.black54),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 16),
                        width: 24,
                        child: const Icon(
                          Icons.arrow_right,
                          color: Colors.black54,
                          size: 40,
                        ),
                      ),
                    ],
                  )),
            ),
          ),
          // 以下為彩蛋，請自行刪除
          const Expanded(
            child: SizedBox(),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: contextHeight * 0.1,
              width: contextHeight * 0.1,
              child: GestureDetector(
                onTap: () async {
                  countdown++;
                  // debugPrint(countdown);
                  if (countdown > 50) {
                    countdown = 0;
                    easterEgg(context);
                  }
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    // TODO 可以做一個 alert
    await Auth().signOut();
  }
}

class SetLanguagePage extends StatefulWidget {
  final IndexControl currentPage;
  const SetLanguagePage({super.key, required this.currentPage});

  @override
  State<SetLanguagePage> createState() => _SetLanguagePageState();
}

class _SetLanguagePageState extends State<SetLanguagePage> {
  late Widget widgetHolder;

  // ignore: prefer_typing_uninitialized_variables
  late var _currentLanguageSelection;
  @override
  Widget build(BuildContext context) {
    _currentLanguageSelection = context.locale.toString();
    // 放在 build method 裡面就可以在 initstate 的時候被更新到
    List<String> languages = [
      "TRANS_LANGUAGE_ZH".tr(),
      "TRANS_LANGUAGE_IDN".tr(),
      "TRANS_LANGUAGE_EN".tr()
    ];
    final List<String> languageFlags = ['tw', 'id', 'us'];
    final List<String> languageSettings = ['zh', 'id', 'en'];
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double leftRightMargin = contextWidth * 0.06;

    return Container(
      margin: EdgeInsets.only(
          top: contextHeight * 0.03,
          left: leftRightMargin,
          right: leftRightMargin),
      child: Column(children: [
        Container(
          alignment: Alignment.centerLeft,
          margin: EdgeInsets.only(bottom: contextHeight * 0.05),
          child: Text(
            "ACC_HOME_LANG_BTN".tr(),
            style: TextStyle(fontSize: 20 / textScale),
          ),
        ),
        Expanded(
            child: ListView.separated(
                controller: ScrollController(),
                separatorBuilder: (_, __) =>
                    SizedBox(height: contextHeight * 0.01),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  return RadioListTile(
                    selected: true,
                    controlAffinity: ListTileControlAffinity.trailing,
                    // value: languages[index],
                    value: languageSettings[index],
                    groupValue: _currentLanguageSelection,
                    title: Row(
                      children: [
                        Container(
                            margin: EdgeInsets.only(right: contextWidth * 0.06),
                            width: contextWidth * 0.06,
                            child: CircleFlag(
                              languageFlags[index],
                              size: 24,
                            )),
                        Expanded(
                          child: Text(
                            languages[index],
                            style: TextStyle(
                                fontSize: 18 / textScale,
                                color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                    onChanged: (value) {
                      setState(() {
                        _currentLanguageSelection = value.toString();
                        widget.currentPage.setLanguage(value.toString());
                      });
                    },
                  );
                })),
      ]),
    );
  }
}
