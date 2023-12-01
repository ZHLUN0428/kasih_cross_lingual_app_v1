import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:circle_flags/circle_flags.dart'; // 圓形的國旗
import 'package:url_launcher/url_launcher.dart';

import 'about_us.dart';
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

    final double leftRightMargin = contextWidth * 0.06;

    int countdown = 0;
    return Container(
      margin: EdgeInsets.only(
          top: contextHeight * 0.02,
          left: leftRightMargin,
          right: leftRightMargin),
      child: ListView(
        children: [
          _buildBtn("ACC_HOME_LANG_BTN".tr(), () {
            Widget widgetHolder =
                SetLanguagePage(currentPage: widget.currentPage);
            widget.currentPage.pagePush(
                context.widget, widgetHolder); // 在這行就會自動 setstate 所以不需要特別弄
            widget.currentPage.refresh();
          }, Icons.language_rounded),

          _buildBtn("ACC_FAQ_BTN".tr(), () async {
            // TODO 改成他們給的表單
            launchUrl(Uri.parse(
                "https://docs.google.com/forms/d/e/1FAIpQLSciV9CkEKQFowXqZNfMOCdBSywBjl9K-i5bVJqU2hfEU2XG-A/viewform?usp=sf_link"));
          }, Icons.question_answer),

          _buildBtn("ACC_ABOUT_US".tr(), () {
            Widget widgetHolder = AboutUs(currentPage: widget.currentPage);
            widget.currentPage.pagePush(context.widget, widgetHolder);
          }, Icons.add_box_outlined),
          _buildBtn("RES_PRESSURE_TEST".tr(), () {
            launchUrl(Uri.parse(
                "https://docs.google.com/forms/d/e/1FAIpQLSdzecwASZq7IPDfnXUd5BF9AWHAPEjnZiM9jy7C_NTqUOZh2Q/viewform?usp=sf_link"));
          }, Icons.forum_rounded),
          _buildBtn(
              "ACC_DELETE_ACCOUNT".tr(), _deleteUser, Icons.delete_forever),
          _buildBtn("ACC_LOGOUT_BTN".tr(), _signOut, Icons.login_outlined),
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

  // AboutUs(
  // 主頁
  // currentPage: currentPage,
  // ),
  Widget _buildBtn(String btnTitle, dynamic onpressFunction, IconData icon) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    final double labelTextMargin = contextWidth * 0.08;
    return Container(
      margin: EdgeInsets.only(top: contextHeight * 0.02),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            backgroundColor: Colors.grey[100]),
        onPressed: onpressFunction,
        child: Container(
          height: contextHeight * 0.1,
          padding: EdgeInsets.only(
              top: contextHeight * 0.01, bottom: contextHeight * 0.01),
          child: Row(
            children: [
              Container(
                margin: EdgeInsets.only(right: labelTextMargin),
                width: contextWidth * 0.06,
                child: Icon(
                  icon,
                  color: Colors.black54,
                  size: 40 / textScale,
                ),
              ),
              Expanded(
                child: Text(
                  btnTitle,
                  style: TextStyle(
                      fontSize: 25 / textScale, color: Colors.black54),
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
          ),
        ),
      ),
    );
  }

  Future<void> _deleteUser() async {
    // 在正式 submit 之前要先確認
    bool confirmed = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('ALERT_DELETE_ACCOUNT_TITLE'.tr()),
          content: Text('ALERT_DELETE_ACCOUNT_BODY'.tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('ALERT_CANCEL'.tr()),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text('ALERT_ACCEPT'.tr()),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await Auth().deleteUserAccount();
      // await Auth().signOut();
    }
  }

  Future<void> _signOut() async {
    bool confirmed = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('ALERT_LOGOUT_TITLE'.tr()),
          content: Text('ALERT_LOGOUT_BODY'.tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('ALERT_CANCEL'.tr()),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text('ALERT_ACCEPT'.tr()),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await Auth().signOut();
    }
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
